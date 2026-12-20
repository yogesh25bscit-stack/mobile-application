import 'package:flutter/material.dart';

import '../data/checklist_data.dart';
import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../services/storage_service.dart';

/// Holds assessment answers, saved assessments/checklists, and theme preference.
class AppController extends ChangeNotifier {
  AppController({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;

  final Map<String, AssessmentStatus> _answers = <String, AssessmentStatus>{};
  List<SavedChecklist> _savedChecklists = <SavedChecklist>[];
  ThemeMode _themeMode = ThemeMode.system;
  bool _initialized = false;
  bool _isSubmitted = false;

  bool get initialized => _initialized;
  bool get isSubmitted => _isSubmitted;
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
    _isSubmitted = false;
    notifyListeners();
    await _storage.saveAssessment(_answers);
  }

  Future<void> loadAnswersIntoCurrent(
    Map<String, AssessmentStatus> snapshot,
  ) async {
    _answers
      ..clear()
      ..addAll(snapshot);
    _isSubmitted = false;
    notifyListeners();
    await _storage.saveAssessment(_answers);
  }

  void markSubmitted() {
    _isSubmitted = true;
    notifyListeners();
  }

  Future<void> resetAssessment() async {
    _answers.clear();
    _isSubmitted = false;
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

  int get answeredCount => ChecklistData.items
      .where((ChecklistItem item) => statusFor(item.id).isAnswered)
      .length;

  // Kept for backward compatibility in UI/tests
  int get assessedCount => answeredCount;

  int get completedCount => ChecklistData.items
      .where((ChecklistItem item) =>
          statusFor(item.id) == AssessmentStatus.completed)
      .length;

  int get completeCount => completedCount;

  int get notCompletedCount => ChecklistData.items
      .where((ChecklistItem item) =>
          statusFor(item.id) == AssessmentStatus.notCompleted)
      .length;

  int get missingCount => notCompletedCount;

  int get notApplicableCount => ChecklistData.items
      .where((ChecklistItem item) =>
          statusFor(item.id) == AssessmentStatus.notApplicable)
      .length;

  int get unansweredCount => totalCount - answeredCount;
  int get unassessedCount => unansweredCount;

  double get assessmentCompletionProgress =>
      totalCount == 0 ? 0.0 : answeredCount / totalCount;

  /// Completion percentage excluding Not Applicable items from the denominator.
  double get readinessScore {
    final int applicable = totalCount - notApplicableCount;
    if (applicable <= 0) {
      return answeredCount > 0 ? 1.0 : 0.0;
    }
    return completedCount / applicable;
  }

  int get readinessPercent => (readinessScore * 100).round();

  String get readinessLabel {
    if (answeredCount == 0) return 'Not Started';
    final int pct = readinessPercent;
    if (pct >= 80) return 'Well Prepared';
    if (pct >= 55) return 'Moderate Progress';
    if (pct >= 30) return 'Gaps Identified';
    return 'Early Stage';
  }

  /// Category-wise completion (excluding Not Applicable items).
  double phaseReadiness(BreachPhase phase) {
    final List<ChecklistItem> phaseItems = ChecklistData.byPhase(phase);
    if (phaseItems.isEmpty) return 0.0;
    int applicable = 0;
    int done = 0;
    for (final ChecklistItem item in phaseItems) {
      final AssessmentStatus s = statusFor(item.id);
      if (s == AssessmentStatus.notApplicable) continue;
      applicable++;
      if (s == AssessmentStatus.completed) done++;
    }
    if (applicable == 0) return 1.0;
    return done / applicable;
  }

  /// Missing actions = ONLY items marked [AssessmentStatus.notCompleted],
  /// automatically excluding [AssessmentStatus.notApplicable] and sorted by
  /// explainable priority (High -> Medium -> Low).
  List<ChecklistItem> get missingActions {
    final List<ChecklistItem> missing = ChecklistData.items
        .where((ChecklistItem item) =>
            statusFor(item.id) == AssessmentStatus.notCompleted)
        .toList();

    missing.sort((ChecklistItem a, ChecklistItem b) {
      final int priorityCmp =
          a.priority.sortOrder.compareTo(b.priority.sortOrder);
      if (priorityCmp != 0) return priorityCmp;
      return a.phase.index.compareTo(b.phase.index);
    });
    return missing;
  }

  List<ChecklistItem> get prioritizedGaps => missingActions;

  /// Saves an assessment snapshot and prioritized follow-up checklist.
  Future<SavedChecklist> savePrioritizedChecklist({
    required String title,
    bool isSubmittedAssessment = true,
  }) async {
    final DateTime now = DateTime.now();
    final List<SavedFollowUpItem> followUps = missingActions
        .map(
          (ChecklistItem item) => SavedFollowUpItem(
            itemId: item.id,
            title: item.title,
            phase: item.phase,
            priority: item.priority,
            priorityReason: item.priorityReason,
            suggestedNextStep: item.suggestedNextStep,
            actionSteps: item.actionSteps,
            isDone: false,
          ),
        )
        .toList();

    final SavedChecklist saved = SavedChecklist(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.trim().isEmpty ? 'Breach Assessment Plan' : title.trim(),
      createdAt: now,
      updatedAt: now,
      completionPercent: readinessPercent,
      statusLabel: readinessLabel,
      completedCountAtSave: completedCount,
      notCompletedCountAtSave: notCompletedCount,
      notApplicableCountAtSave: notApplicableCount,
      isSubmittedAssessment: isSubmittedAssessment,
      answersSnapshot: Map<String, AssessmentStatus>.from(_answers),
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
