import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:legal_awareness/models/breach_case.dart';
import 'package:legal_awareness/models/checklist_item.dart';
import 'package:legal_awareness/models/saved_checklist.dart';
import 'package:legal_awareness/models/user_profile.dart';
import 'package:legal_awareness/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('migrates v1 saved assessments & checklists safely into v2 history',
      () async {
    final SavedChecklist legacySaved = SavedChecklist(
      id: 'legacy-1',
      title: 'Old Saved Plan',
      createdAt: DateTime(2025, 1, 10, 12, 0),
      updatedAt: DateTime(2025, 1, 10, 12, 0),
      completionPercent: 65,
      statusLabel: 'Partly Ready',
      completedCountAtSave: 5,
      notCompletedCountAtSave: 3,
      notApplicableCountAtSave: 0,
      isSubmittedAssessment: true,
      answersSnapshot: const <String, AssessmentStatus>{
        'chk-id-1': AssessmentStatus.completed,
      },
      items: const <SavedFollowUpItem>[],
    );

    SharedPreferences.setMockInitialValues(<String, Object>{
      'legal_awareness_assessment_v1':
          jsonEncode(<String, String>{'chk-id-1': 'completed'}),
      'legal_awareness_saved_v1': jsonEncode(<Map<String, dynamic>>[
        legacySaved.toJson(),
      ]),
    });

    final AppController controller = AppController();
    await controller.init();

    // Existing v1 data must remain intact
    expect(controller.statusFor('chk-id-1'), AssessmentStatus.completed);
    expect(controller.savedChecklists.length, 1);
    expect(controller.savedChecklists.first.title, 'Old Saved Plan');

    // Migrated history event created automatically
    expect(controller.history.length, 1);
    expect(controller.history.first.type, HistoryEventType.assessmentCompleted);
    expect(controller.history.first.message, contains('Old Saved Plan'));

    // New profile & case persistence works alongside migrated data
    await controller.completeOnboarding(
      name: 'Arjun',
      userType: UserType.student,
      region: 'India',
      language: AppLanguage.en,
    );
    final BreachCase created = await controller.createCaseFromMissingActions(
      title: 'Follow-Up Test',
    );
    expect(controller.cases.length, 1);
    expect(controller.findCaseById(created.id)?.title, 'Follow-Up Test');
  });
}
