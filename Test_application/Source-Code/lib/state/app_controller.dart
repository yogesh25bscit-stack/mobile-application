import 'package:flutter/material.dart';

import '../data/checklist_data.dart';
import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../services/storage_service.dart';

/// Holds assessment answers, saved prioritized checklists, and theme preference.
class AppController extends ChangeNotifier {
  AppController({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;

  final Map<String, AssessmentStatus> _answers = <String, AssessmentStatus>{};
  List<SavedChecklist> _savedChecklists = <SavedChecklist>[];
  ThemeMode _themeMode = ThemeMode.system;
  bool _initialized = false;

  bool get initialized => _initialized;
  ThemeMode get themeMode => _themeMode;
  List<ChecklistItem> get allItems => ChecklistData.items;
  List<SavedChecklist> get savedChecklists =>
      List<SavedChecklist>.unmodifiable(_savedChecklists);

  Future<void> init() async {
    final Map<String, AssessmentStatus> storedAnswers =
        await _storage.loadAssessment();
    final List<SavedChecklist> storedLists =
        await _storage.loadSavedChecklists();
    final ThemeMode storedTheme = await _storage.loadThemeMode();

    _answers
      ..clear()
      ..addAll(storedAnswers);
    _savedChecklists = storedLists;
    _themeMode = storedTheme;
    _initialized = true;
    notifyListeners();
  }

  AssessmentStatus statusFor(String itemId) {
    return _answers[itemId] ?? AssessmentStatus.notAssessed;
  }

  Future<void> setStatus(String itemId, AssessmentStatus status) async {
    _answers[itemId] = status;
    notifyListeners();
    await _storage.saveAssessment(_answers);
  }

  Future<void> resetAssessment() async {
    _answers.clear();
    notifyListeners();
    await _storage.saveAssessment(_answers);
  }

  Future<void> cycleThemeMode() async {
    switch (_themeMode) {
      case ThemeMode.system:
        _themeMode = ThemeMode.light;
        break;
      case ThemeMode.light:
        _themeMode = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        _themeMode = ThemeMode.system;
        break;
    }
    notifyListeners();
    await _storage.saveThemeMode(_themeMode);
  }

  int get totalCount => ChecklistData.items.length;

  int get assessedCount => ChecklistData.items
      .where((ChecklistItem item) =>
          statusFor(item.id) != AssessmentStatus.notAssessed)
      .length;

  int get completeCount => ChecklistData.items
      .where(
          (ChecklistItem item) => statusFor(item.id) == AssessmentStatus.complete)
      .length;

  int get partialCount => ChecklistData.items
      .where(
          (ChecklistItem item) => statusFor(item.id) == AssessmentStatus.partial)
      .length;

  int get missingCount => ChecklistData.items
      .where(
          (ChecklistItem item) => statusFor(item.id) == AssessmentStatus.missing)
      .length;

  int get unassessedCount => totalCount - assessedCount;

  double get assessmentCompletionProgress =>
      totalCount == 0 ? 0.0 : assessedCount / totalCount;

  /// Score from 0.0 to 1.0 (`Complete` = 1.0, `Partial` = 0.5, others = 0.0).
  double get readinessScore {
    if (totalCount == 0) return 0.0;
    double points = 0.0;
    for (final ChecklistItem item in ChecklistData.items) {
      points += statusFor(item.id).scoreWeight;
    }
    return points / totalCount;
  }

  int get readinessPercent => (readinessScore * 100).round();

  String get readinessLabel {
    if (assessedCount == 0) return 'Not Started';
    final int pct = readinessPercent;
    if (pct >= 80) return 'Strong Readiness';
    if (pct >= 55) return 'Progressing';
    if (pct >= 30) return 'Needs Attention';
    return 'Critical Risk';
  }

  double phaseReadiness(BreachPhase phase) {
    final List<ChecklistItem> phaseItems = ChecklistData.byPhase(phase);
    if (phaseItems.isEmpty) return 0.0;
    double points = 0.0;
    for (final ChecklistItem item in phaseItems) {
      points += statusFor(item.id).scoreWeight;
    }
    return points / phaseItems.length;
  }

  /// Missing, partial, and unassessed actions sorted by urgency (`Critical` first),
  /// placing `Missing` ahead of `Partial` and `Not Assessed` within the same priority.
  List<ChecklistItem> get prioritizedGaps {
    final List<ChecklistItem> gaps = ChecklistData.items
        .where((ChecklistItem item) =>
            statusFor(item.id) != AssessmentStatus.complete)
        .toList();

    gaps.sort((ChecklistItem a, ChecklistItem b) {
      final int priorityCmp =
          a.priority.sortOrder.compareTo(b.priority.sortOrder);
      if (priorityCmp != 0) return priorityCmp;

      int statusRank(AssessmentStatus s) {
        switch (s) {
          case AssessmentStatus.missing:
            return 0;
          case AssessmentStatus.partial:
            return 1;
          case AssessmentStatus.notAssessed:
            return 2;
          case AssessmentStatus.complete:
            return 3;
        }
      }

      final int statusCmp =
          statusRank(statusFor(a.id)).compareTo(statusRank(statusFor(b.id)));
      if (statusCmp != 0) return statusCmp;

      return a.phase.index.compareTo(b.phase.index);
    });

    return gaps;
  }

  /// Saves a prioritized follow-up checklist snapshot from current gaps.
  Future<SavedChecklist> savePrioritizedChecklist({
    required String title,
    bool includeUnassessed = true,
  }) async {
    final DateTime now = DateTime.now();
    final List<ChecklistItem> sourceItems = prioritizedGaps.where(
      (ChecklistItem item) {
        final AssessmentStatus s = statusFor(item.id);
        if (includeUnassessed) return true;
        return s.needsFollowUp;
      },
    ).toList();

    final List<SavedFollowUpItem> followUps = sourceItems
        .map(
          (ChecklistItem item) => SavedFollowUpItem(
            itemId: item.id,
            title: item.title,
            phase: item.phase,
            priority: item.priority,
            dueWindow: item.dueWindow,
            originalStatus: statusFor(item.id),
            actionSteps: item.actionSteps,
            isDone: false,
          ),
        )
        .toList();

    final SavedChecklist saved = SavedChecklist(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.trim().isEmpty ? 'Breach Follow-Up Plan' : title.trim(),
      createdAt: now,
      updatedAt: now,
      readinessPercent: readinessPercent,
      readinessLabel: readinessLabel,
      items: followUps,
    );

    _savedChecklists = <SavedChecklist>[saved, ..._savedChecklists];
    notifyListeners();
    await _storage.saveChecklists(_savedChecklists);
    return saved;
  }

  SavedChecklist? findSavedById(String id) {
    for (final SavedChecklist list in _savedChecklists) {
      if (list.id == id) return list;
    }
    return null;
  }

  Future<void> toggleFollowUpItem(String checklistId, String itemId) async {
    final int idx =
        _savedChecklists.indexWhere((SavedChecklist c) => c.id == checklistId);
    if (idx == -1) return;
    final SavedChecklist current = _savedChecklists[idx];
    final List<SavedFollowUpItem> updatedItems = current.items.map(
      (SavedFollowUpItem item) {
        if (item.itemId != itemId) return item;
        return item.copyWith(isDone: !item.isDone);
      },
    ).toList();

    final List<SavedChecklist> next = List<SavedChecklist>.from(_savedChecklists);
    next[idx] = current.copyWith(
      items: updatedItems,
      updatedAt: DateTime.now(),
    );
    _savedChecklists = next;
    notifyListeners();
    await _storage.saveChecklists(_savedChecklists);
  }

  Future<void> updateFollowUpNote(
    String checklistId,
    String itemId,
    String note,
  ) async {
    final int idx =
        _savedChecklists.indexWhere((SavedChecklist c) => c.id == checklistId);
    if (idx == -1) return;
    final SavedChecklist current = _savedChecklists[idx];
    final List<SavedFollowUpItem> updatedItems = current.items.map(
      (SavedFollowUpItem item) {
        if (item.itemId != itemId) return item;
        return item.copyWith(note: note.trim());
      },
    ).toList();

    final List<SavedChecklist> next = List<SavedChecklist>.from(_savedChecklists);
    next[idx] = current.copyWith(
      items: updatedItems,
      updatedAt: DateTime.now(),
    );
    _savedChecklists = next;
    notifyListeners();
    await _storage.saveChecklists(_savedChecklists);
  }

  Future<void> deleteSavedChecklist(String checklistId) async {
    _savedChecklists = _savedChecklists
        .where((SavedChecklist list) => list.id != checklistId)
        .toList();
    notifyListeners();
    await _storage.saveChecklists(_savedChecklists);
  }
}
