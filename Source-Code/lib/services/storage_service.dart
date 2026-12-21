import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/breach_case.dart';
import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../models/user_profile.dart';

/// Offline-first persistence backed by [SharedPreferences] with versioning
/// and safe migration from v1 (assessment + saved checklists only).
class StorageService {
  static const int currentVersion = 2;

  static const String _versionKey = 'legal_awareness_storage_version';
  static const String _assessmentKey = 'legal_awareness_assessment_v1';
  static const String _savedChecklistsKey = 'legal_awareness_saved_v1';
  static const String _themeModeKey = 'legal_awareness_theme_v1';

  // v2 keys
  static const String _profileKey = 'legal_awareness_profile_v2';
  static const String _casesKey = 'legal_awareness_cases_v2';
  static const String _historyKey = 'legal_awareness_history_v2';
  static const String _textScaleKey = 'legal_awareness_text_scale_v2';
  static const String _remindersKey = 'legal_awareness_reminders_v2';
  static const String _streakDaysKey = 'legal_awareness_streak_days_v2';
  static const String _lastActiveDateKey = 'legal_awareness_last_active_v2';

  /// Ensures older v1 data is safely preserved when upgrading to v2.
  Future<void> migrateIfNeeded() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int storedVersion = prefs.getInt(_versionKey) ?? 1;
    if (storedVersion >= currentVersion) return;

    // v1 -> v2: keep assessment, saved checklists, and theme intact.
    // Ensure existing saved assessments generate initial history events
    // only if no v2 history exists yet.
    if (!prefs.containsKey(_historyKey)) {
      final List<SavedChecklist> existingSaved = await loadSavedChecklists();
      final List<HistoryEvent> migratedHistory = existingSaved
          .map(
            (SavedChecklist s) => HistoryEvent(
              id: 'mig_${s.id}',
              type: HistoryEventType.assessmentCompleted,
              assessmentId: s.id,
              message:
                  'Assessment "${s.title}" saved (${s.completionPercent}%)',
              timestamp: s.createdAt,
            ),
          )
          .toList();
      await saveHistory(migratedHistory);
    }

    await prefs.setInt(_versionKey, currentVersion);
  }

  Future<Map<String, AssessmentStatus>> loadAssessment() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_assessmentKey);
    if (raw == null || raw.isEmpty) {
      return <String, AssessmentStatus>{};
    }
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (String key, dynamic value) => MapEntry<String, AssessmentStatus>(
          key,
          AssessmentStatusX.fromName(value.toString()),
        ),
      );
    } catch (_) {
      return <String, AssessmentStatus>{};
    }
  }

  Future<void> saveAssessment(Map<String, AssessmentStatus> answers) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Map<String, String> serialized = answers.map(
      (String key, AssessmentStatus value) =>
          MapEntry<String, String>(key, value.name),
    );
    await prefs.setString(_assessmentKey, jsonEncode(serialized));
  }

  Future<List<SavedChecklist>> loadSavedChecklists() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_savedChecklistsKey);
    if (raw == null || raw.isEmpty) {
      return <SavedChecklist>[];
    }
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SavedChecklist.fromJson)
          .toList();
    } catch (_) {
      return <SavedChecklist>[];
    }
  }

  Future<void> saveChecklists(List<SavedChecklist> lists) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> payload =
        lists.map((SavedChecklist list) => list.toJson()).toList();
    await prefs.setString(_savedChecklistsKey, jsonEncode(payload));
  }

  Future<ThemeMode> loadThemeMode() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? value = prefs.getString(_themeModeKey);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<UserProfile?> loadProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<List<BreachCase>> loadCases() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_casesKey);
    if (raw == null || raw.isEmpty) return <BreachCase>[];
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(BreachCase.fromJson)
          .toList();
    } catch (_) {
      return <BreachCase>[];
    }
  }

  Future<void> saveCases(List<BreachCase> cases) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> payload =
        cases.map((BreachCase c) => c.toJson()).toList();
    await prefs.setString(_casesKey, jsonEncode(payload));
  }

  Future<List<HistoryEvent>> loadHistory() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return <HistoryEvent>[];
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(HistoryEvent.fromJson)
          .toList();
    } catch (_) {
      return <HistoryEvent>[];
    }
  }

  Future<void> saveHistory(List<HistoryEvent> events) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> payload =
        events.map((HistoryEvent e) => e.toJson()).toList();
    await prefs.setString(_historyKey, jsonEncode(payload));
  }

  Future<AppTextScale> loadTextScale() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return AppTextScaleX.fromName(prefs.getString(_textScaleKey));
  }

  Future<void> saveTextScale(AppTextScale scale) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_textScaleKey, scale.name);
  }

  Future<bool> loadRemindersEnabled() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_remindersKey) ?? false;
  }

  Future<void> saveRemindersEnabled(bool enabled) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_remindersKey, enabled);
  }

  Future<int> loadStreakDays() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakDaysKey) ?? 0;
  }

  Future<String?> loadLastActiveDate() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastActiveDateKey);
  }

  Future<void> saveStreak(int days, String dateKey) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_streakDaysKey, days);
    await prefs.setString(_lastActiveDateKey, dateKey);
  }

  Future<void> clearAllData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_assessmentKey);
    await prefs.remove(_savedChecklistsKey);
    await prefs.remove(_profileKey);
    await prefs.remove(_casesKey);
    await prefs.remove(_historyKey);
    await prefs.remove(_streakDaysKey);
    await prefs.remove(_lastActiveDateKey);
    await prefs.setInt(_versionKey, currentVersion);
  }
}
