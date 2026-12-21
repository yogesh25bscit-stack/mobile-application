import 'package:flutter/material.dart';

import '../data/checklist_data.dart';
import '../models/breach_case.dart';
import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';

/// Holds assessment answers, saved checklists, breach cases, user profile,
/// unified history, theme, accessibility text scale, reminders, and streak.
class AppController extends ChangeNotifier {
  AppController({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;

  final Map<String, AssessmentStatus> _answers = <String, AssessmentStatus>{};
  List<SavedChecklist> _savedChecklists = <SavedChecklist>[];
  List<BreachCase> _cases = <BreachCase>[];
  List<HistoryEvent> _history = <HistoryEvent>[];
  UserProfile _profile = UserProfile(createdAt: DateTime.now());
  ThemeMode _themeMode = ThemeMode.system;
  AppTextScale _textScale = AppTextScale.normal;
  bool _remindersEnabled = false;
  int _streakDays = 0;
  bool _initialized = false;
  bool _isSubmitted = false;

  bool get initialized => _initialized;
  bool get isSubmitted => _isSubmitted;
  ThemeMode get themeMode => _themeMode;
  AppTextScale get textScale => _textScale;
  bool get remindersEnabled => _remindersEnabled;
  int get streakDays => _streakDays;
  UserProfile get profile => _profile;
  bool get onboardingDone => _profile.onboardingDone;
  List<ChecklistItem> get allItems => ChecklistData.items;
  List<SavedChecklist> get savedChecklists =>
      List<SavedChecklist>.unmodifiable(_savedChecklists);
  List<BreachCase> get cases => List<BreachCase>.unmodifiable(_cases);
  List<BreachCase> get openCases =>
      _cases.where((BreachCase c) => c.status.isActive).toList();
  List<BreachCase> get resolvedCases =>
      _cases.where((BreachCase c) => !c.status.isActive).toList();

  /// Unified history newest first.
  List<HistoryEvent> get history {
    final List<HistoryEvent> copy = List<HistoryEvent>.from(_history);
    copy.sort((HistoryEvent a, HistoryEvent b) =>
        b.timestamp.compareTo(a.timestamp));
    return List<HistoryEvent>.unmodifiable(copy);
  }

  /// True if the user earned the "Prepared" badge (80%+ readiness).
  bool get hasPreparedBadge {
    if (readinessPercent >= 80 && answeredCount > 0) return true;
    return _savedChecklists.any(
      (SavedChecklist s) => s.completionPercent >= 80,
    );
  }

  /// Top pending actions across all open cases (High -> Medium -> Low).
  List<({BreachCase breachCase, CaseAction action})> get topPendingActions {
    final List<({BreachCase breachCase, CaseAction action})> result =
        <({BreachCase breachCase, CaseAction action})>[];
    for (final BreachCase c in openCases) {
      for (final CaseAction a in c.actions) {
        if (!a.done) {
          result.add((breachCase: c, action: a));
        }
      }
    }
    result.sort((a, b) =>
        a.action.priority.sortOrder.compareTo(b.action.priority.sortOrder));
    return result;
  }

  /// Total count of pending actions across open cases.
  int get totalPendingCaseActions => topPendingActions.length;

  /// Assessment scores sorted oldest-first for the readiness trend chart.
  List<({DateTime date, int percent, String title})> get readinessTrend {
    final List<SavedChecklist> sorted =
        List<SavedChecklist>.from(_savedChecklists)
          ..sort((SavedChecklist a, SavedChecklist b) =>
              a.createdAt.compareTo(b.createdAt));
    return sorted
        .map(
          (SavedChecklist s) => (
            date: s.createdAt,
            percent: s.completionPercent,
            title: s.title,
          ),
        )
        .toList();
  }

  String _dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> init() async {
    await _storage.migrateIfNeeded();

    final Map<String, AssessmentStatus> storedAnswers =
        await _storage.loadAssessment();
    final List<SavedChecklist> storedLists =
        await _storage.loadSavedChecklists();
    final ThemeMode storedTheme = await _storage.loadThemeMode();
    final UserProfile? storedProfile = await _storage.loadProfile();
    final List<BreachCase> storedCases = await _storage.loadCases();
    final List<HistoryEvent> storedHistory = await _storage.loadHistory();
    final AppTextScale storedScale = await _storage.loadTextScale();
    final bool storedReminders = await _storage.loadRemindersEnabled();
    final int storedStreak = await _storage.loadStreakDays();
    final String? lastActive = await _storage.loadLastActiveDate();

    _answers
      ..clear()
      ..addAll(storedAnswers);
    _savedChecklists = storedLists;
    _themeMode = storedTheme;
    _profile = storedProfile ?? UserProfile(createdAt: DateTime.now());
    _cases = storedCases;
    _history = storedHistory;
    _textScale = storedScale;
    _remindersEnabled = storedReminders;

    // Update daily streak
    final DateTime now = DateTime.now();
    final String today = _dateKey(now);
    final String yesterday = _dateKey(now.subtract(const Duration(days: 1)));
    if (lastActive == today) {
      _streakDays = storedStreak == 0 ? 1 : storedStreak;
    } else if (lastActive == yesterday) {
      _streakDays = storedStreak + 1;
      await _storage.saveStreak(_streakDays, today);
    } else {
      _streakDays = 1;
      await _storage.saveStreak(_streakDays, today);
    }

    _initialized = true;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Profile & Settings
  // ---------------------------------------------------------------------------

  Future<void> updateProfile(UserProfile updated) async {
    _profile = updated;
    notifyListeners();
    await _storage.saveProfile(_profile);
  }

  Future<void> completeOnboarding({
    required String name,
    required UserType userType,
    required String region,
    required AppLanguage language,
  }) async {
    _profile = _profile.copyWith(
      name: name.trim(),
      userType: userType,
      region: region,
      language: language,
      onboardingDone: true,
    );
    notifyListeners();
    await _storage.saveProfile(_profile);
  }

  Future<void> setTextScale(AppTextScale scale) async {
    _textScale = scale;
    notifyListeners();
    await _storage.saveTextScale(scale);
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    _remindersEnabled = enabled;
    notifyListeners();
    await _storage.saveRemindersEnabled(enabled);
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

  Future<void> clearAllData() async {
    _answers.clear();
    _savedChecklists = <SavedChecklist>[];
    _cases = <BreachCase>[];
    _history = <HistoryEvent>[];
    _profile = UserProfile(
      onboardingDone: true,
      createdAt: DateTime.now(),
    );
    _isSubmitted = false;
    _streakDays = 1;
    notifyListeners();
    await _storage.clearAllData();
    await _storage.saveProfile(_profile);
    await _storage.saveStreak(1, _dateKey(DateTime.now()));
  }

  // ---------------------------------------------------------------------------
  // Cases & History
  // ---------------------------------------------------------------------------

  Future<void> _recordHistory(HistoryEvent event) async {
    _history = <HistoryEvent>[event, ..._history];
    await _storage.saveHistory(_history);
  }

  BreachCase? findCaseById(String id) {
    for (final BreachCase c in _cases) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<BreachCase> addCase(BreachCase breachCase) async {
    final DateTime now = DateTime.now();
    final HistoryEvent createdEvent = HistoryEvent(
      id: 'ev_${now.microsecondsSinceEpoch}',
      type: HistoryEventType.caseCreated,
      caseId: breachCase.id,
      message: 'Started case "${breachCase.title}"',
      timestamp: now,
    );
    final BreachCase withEvent = breachCase.copyWith(
      events: <HistoryEvent>[createdEvent, ...breachCase.events],
      updatedAt: now,
    );
    _cases = <BreachCase>[withEvent, ..._cases];
    notifyListeners();
    await _storage.saveCases(_cases);
    await _recordHistory(createdEvent);
    return withEvent;
  }

  Future<void> toggleCaseAction(String caseId, String actionId) async {
    final int idx = _cases.indexWhere((BreachCase c) => c.id == caseId);
    if (idx == -1) return;
    final BreachCase current = _cases[idx];
    final DateTime now = DateTime.now();
    String? completedTitle;
    bool nowDone = false;

    final List<CaseAction> updatedActions = current.actions.map((CaseAction a) {
      if (a.id != actionId) return a;
      nowDone = !a.done;
      completedTitle = a.title;
      return a.copyWith(
        done: nowDone,
        doneAt: nowDone ? now : null,
        clearDoneAt: !nowDone,
      );
    }).toList();

    final List<HistoryEvent> updatedEvents =
        List<HistoryEvent>.from(current.events);
    if (nowDone && completedTitle != null) {
      final HistoryEvent ev = HistoryEvent(
        id: 'ev_${now.microsecondsSinceEpoch}',
        type: HistoryEventType.stepCompleted,
        caseId: caseId,
        message: 'Done: $completedTitle',
        timestamp: now,
      );
      updatedEvents.insert(0, ev);
      await _recordHistory(ev);
    }

    CaseStatus nextStatus = current.status;
    if (current.status == CaseStatus.open && nowDone) {
      nextStatus = CaseStatus.inProgress;
    }

    final List<BreachCase> next = List<BreachCase>.from(_cases);
    next[idx] = current.copyWith(
      actions: updatedActions,
      events: updatedEvents,
      status: nextStatus,
      updatedAt: now,
    );
    _cases = next;
    notifyListeners();
    await _storage.saveCases(_cases);
  }

  Future<void> updateCaseStatus(String caseId, CaseStatus status) async {
    final int idx = _cases.indexWhere((BreachCase c) => c.id == caseId);
    if (idx == -1) return;
    final BreachCase current = _cases[idx];
    if (current.status == status) return;
    final DateTime now = DateTime.now();

    final HistoryEvent ev = HistoryEvent(
      id: 'ev_${now.microsecondsSinceEpoch}',
      type: status == CaseStatus.resolved
          ? HistoryEventType.caseResolved
          : HistoryEventType.statusChanged,
      caseId: caseId,
      message: status == CaseStatus.resolved
          ? 'Resolved case "${current.title}"'
          : 'Status changed to ${status.label} for "${current.title}"',
      timestamp: now,
    );

    final List<BreachCase> next = List<BreachCase>.from(_cases);
    next[idx] = current.copyWith(
      status: status,
      events: <HistoryEvent>[ev, ...current.events],
      updatedAt: now,
      resolvedAt: status == CaseStatus.resolved ? now : null,
      clearResolvedAt: status != CaseStatus.resolved,
    );
    _cases = next;
    notifyListeners();
    await _storage.saveCases(_cases);
    await _recordHistory(ev);
  }

  Future<void> addCaseNote(String caseId, String note) async {
    final String trimmed = note.trim();
    if (trimmed.isEmpty) return;
    final int idx = _cases.indexWhere((BreachCase c) => c.id == caseId);
    if (idx == -1) return;
    final BreachCase current = _cases[idx];
    final DateTime now = DateTime.now();

    final HistoryEvent ev = HistoryEvent(
      id: 'ev_${now.microsecondsSinceEpoch}',
      type: HistoryEventType.noteAdded,
      caseId: caseId,
      message: 'Added a note to "${current.title}"',
      timestamp: now,
    );

    final List<BreachCase> next = List<BreachCase>.from(_cases);
    next[idx] = current.copyWith(
      notes: <String>[trimmed, ...current.notes],
      events: <HistoryEvent>[ev, ...current.events],
      updatedAt: now,
    );
    _cases = next;
    notifyListeners();
    await _storage.saveCases(_cases);
    await _recordHistory(ev);
  }

  Future<void> addCaseEvidence(String caseId, String evidenceNote) async {
    final String trimmed = evidenceNote.trim();
    if (trimmed.isEmpty) return;
    final int idx = _cases.indexWhere((BreachCase c) => c.id == caseId);
    if (idx == -1) return;
    final BreachCase current = _cases[idx];
    final DateTime now = DateTime.now();

    final HistoryEvent ev = HistoryEvent(
      id: 'ev_${now.microsecondsSinceEpoch}',
      type: HistoryEventType.evidenceAdded,
      caseId: caseId,
      message: 'Saved evidence note in "${current.title}"',
      timestamp: now,
    );

    final List<BreachCase> next = List<BreachCase>.from(_cases);
    next[idx] = current.copyWith(
      evidence: <String>[trimmed, ...current.evidence],
      events: <HistoryEvent>[ev, ...current.events],
      updatedAt: now,
    );
    _cases = next;
    notifyListeners();
    await _storage.saveCases(_cases);
    await _recordHistory(ev);
  }

  Future<void> updateCaseExposedData(
    String caseId,
    List<ExposedDataType> exposedData,
    bool dataUnknown,
  ) async {
    final int idx = _cases.indexWhere((BreachCase c) => c.id == caseId);
    if (idx == -1) return;
    final BreachCase current = _cases[idx];
    final DateTime now = DateTime.now();

    final HistoryEvent ev = HistoryEvent(
      id: 'ev_${now.microsecondsSinceEpoch}',
      type: HistoryEventType.dataUpdated,
      caseId: caseId,
      message: 'Updated exposed data list in "${current.title}"',
      timestamp: now,
    );

    final List<BreachCase> next = List<BreachCase>.from(_cases);
    next[idx] = current.copyWith(
      exposedData: exposedData,
      dataUnknown: dataUnknown,
      events: <HistoryEvent>[ev, ...current.events],
      updatedAt: now,
    );
    _cases = next;
    notifyListeners();
    await _storage.saveCases(_cases);
    await _recordHistory(ev);
  }

  Future<void> deleteCase(String caseId) async {
    _cases = _cases.where((BreachCase c) => c.id != caseId).toList();
    notifyListeners();
    await _storage.saveCases(_cases);
  }

  /// Creates a follow-up [BreachCase] directly from the missing (Not Completed)
  /// items in the current assessment, reusing the existing priority sorting.
  Future<BreachCase> createCaseFromMissingActions({String? title}) async {
    final DateTime now = DateTime.now();
    final List<ChecklistItem> missing = missingActions;
    final List<CaseAction> actions = missing
        .map(
          (ChecklistItem item) => CaseAction(
            id: 'act_${item.id}_${now.microsecondsSinceEpoch}',
            stepKey: item.phase.name,
            title: item.title,
            why: item.priorityReason,
            explanation: item.guidance,
            priority: item.priority,
            priorityReason: item.priorityReason,
          ),
        )
        .toList();

    final BreachCase newCase = BreachCase(
      id: 'case_${now.microsecondsSinceEpoch}',
      title: (title == null || title.trim().isEmpty)
          ? 'Readiness Follow-Up ($readinessPercent%)'
          : title.trim(),
      incidentType: IncidentType.notSure,
      exposedData: const <ExposedDataType>[ExposedDataType.unknown],
      dataUnknown: true,
      status: CaseStatus.open,
      actions: actions,
      notes: <String>[
        'Created from readiness check ($completedCount completed, '
            '$notCompletedCount missing, $notApplicableCount not applicable).'
      ],
      createdAt: now,
      updatedAt: now,
    );

    return addCase(newCase);
  }

  // ---------------------------------------------------------------------------
  // Existing Assessment Logic (preserved)
  // ---------------------------------------------------------------------------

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

  int get totalCount => ChecklistData.items.length;

  int get answeredCount => ChecklistData.items
      .where((ChecklistItem item) => statusFor(item.id).isAnswered)
      .length;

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
    if (pct >= 76) return 'Well Prepared';
    if (pct >= 41) return 'Partly Ready';
    return 'High Risk';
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
  /// sorted by explainable priority (High -> Medium -> Low).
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
    await _recordHistory(
      HistoryEvent(
        id: 'ev_${now.microsecondsSinceEpoch}',
        type: HistoryEventType.assessmentCompleted,
        assessmentId: saved.id,
        message:
            'Assessment "${saved.title}" completed (${saved.completionPercent}% - ${saved.statusLabel})',
        timestamp: now,
      ),
    );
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

    final List<SavedChecklist> next =
        List<SavedChecklist>.from(_savedChecklists);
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

    final List<SavedChecklist> next =
        List<SavedChecklist>.from(_savedChecklists);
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
