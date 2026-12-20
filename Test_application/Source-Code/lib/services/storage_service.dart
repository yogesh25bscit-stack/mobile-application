import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';

/// Offline-first persistence backed by [SharedPreferences].
class StorageService {
  static const String _assessmentKey = 'legal_awareness_assessment_v1';
  static const String _savedChecklistsKey = 'legal_awareness_saved_v1';
  static const String _themeModeKey = 'legal_awareness_theme_v1';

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
}
