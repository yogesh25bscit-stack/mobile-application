import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:legal_awareness/data/checklist_data.dart';
import 'package:legal_awareness/main.dart';
import 'package:legal_awareness/models/checklist_item.dart';
import 'package:legal_awareness/models/saved_checklist.dart';
import 'package:legal_awareness/services/pdf_report_service.dart';
import 'package:legal_awareness/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('AppController logic', () {
    test(
        'excludes Not Applicable from completion % and prioritizes Not Completed actions',
        () async {
      final AppController controller = AppController();
      await controller.init();

      expect(controller.answeredCount, 0);
      expect(controller.readinessLabel, 'Not Started');

      // 1 completed, 1 not applicable, 2 not completed (High & Low priority)
      await controller.setStatus('chk-id-1', AssessmentStatus.completed);
      await controller.setStatus('chk-id-2', AssessmentStatus.notApplicable);
      await controller.setStatus('chk-rec-2', AssessmentStatus.notCompleted);
      await controller.setStatus('chk-con-1', AssessmentStatus.notCompleted);

      expect(controller.answeredCount, 4);
      expect(controller.completedCount, 1);
      expect(controller.notCompletedCount, 2);
      expect(controller.notApplicableCount, 1);
      expect(controller.totalCount, ChecklistData.items.length);

      // Missing actions must exclude Not Applicable & Completed, and sort High first
      final List<ChecklistItem> missing = controller.missingActions;
      expect(missing.length, 2);
      expect(missing.first.id, 'chk-con-1');
      expect(missing.first.priority, ActionPriority.high);
      expect(missing.last.id, 'chk-rec-2');
      expect(missing.last.priority, ActionPriority.low);
    });

    test('saves, toggles, adds note, generates PDF, and deletes checklist',
        () async {
      final AppController controller = AppController();
      await controller.init();

      await controller.setStatus('chk-id-1', AssessmentStatus.notCompleted);
      await controller.setStatus('chk-id-2', AssessmentStatus.completed);

      final SavedChecklist saved = await controller.savePrioritizedChecklist(
        title: 'Team Breach Follow-Up',
      );

      expect(saved.items.length, 1);
      expect(saved.items.first.itemId, 'chk-id-1');
      expect(saved.completedCount, 0);

      final Uint8List pdfBytes =
          await PdfReportService.buildFromController(controller);
      expect(pdfBytes.isNotEmpty, isTrue);

      await controller.toggleFollowUpItem(saved.id, 'chk-id-1');
      await controller.updateFollowUpNote(
        saved.id,
        'chk-id-1',
        'Logged inside incident tracker #42',
      );

      final SavedChecklist? reloaded = controller.findSavedById(saved.id);
      expect(reloaded, isNotNull);
      expect(reloaded!.completedCount, 1);
      expect(reloaded.items.first.note, 'Logged inside incident tracker #42');

      await controller.deleteSavedChecklist(saved.id);
      expect(controller.savedChecklists, isEmpty);
    });
  });

  testWidgets('navigates across bottom tabs and renders core content',
      (WidgetTester tester) async {
    final AppController controller = AppController();
    await controller.init();
    await controller.completeOnboarding(
      name: 'Priya',
      userType: controller.profile.userType,
      region: 'India',
      language: controller.profile.language,
    );

    await tester.pumpWidget(LegalAwarenessApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Legal Awareness'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Cases'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Me'), findsOneWidget);

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('What Is a Personal Data Breach?'), findsOneWidget);

    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    expect(find.text('Priya'), findsOneWidget);
  });
}
