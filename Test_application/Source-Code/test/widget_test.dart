import 'package:flutter_test/flutter_test.dart';
import 'package:legal_awareness/data/checklist_data.dart';
import 'package:legal_awareness/main.dart';
import 'package:legal_awareness/models/checklist_item.dart';
import 'package:legal_awareness/models/saved_checklist.dart';
import 'package:legal_awareness/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('AppController logic', () {
    test('calculates readiness score and prioritizes missing critical actions',
        () async {
      final AppController controller = AppController();
      await controller.init();

      expect(controller.assessedCount, 0);
      expect(controller.readinessLabel, 'Not Started');

      // Mark one critical item complete, one medium missing, one critical missing.
      await controller.setStatus('chk-det-1', AssessmentStatus.complete);
      await controller.setStatus('chk-rec-3', AssessmentStatus.missing);
      await controller.setStatus('chk-con-1', AssessmentStatus.missing);
      await controller.setStatus('chk-det-2', AssessmentStatus.partial);

      expect(controller.assessedCount, 4);
      expect(controller.completeCount, 1);
      expect(controller.missingCount, 2);
      expect(controller.partialCount, 1);
      expect(controller.totalCount, ChecklistData.items.length);

      // First gap should be a Critical + Missing item.
      final ChecklistItem topGap = controller.prioritizedGaps.first;
      expect(topGap.id, 'chk-con-1');
      expect(topGap.priority, ActionPriority.critical);
    });

    test('saves, toggles, adds note, and deletes a prioritized checklist',
        () async {
      final AppController controller = AppController();
      await controller.init();

      await controller.setStatus('chk-det-1', AssessmentStatus.missing);
      await controller.setStatus('chk-det-2', AssessmentStatus.partial);

      final SavedChecklist saved = await controller.savePrioritizedChecklist(
        title: 'Team Breach Follow-Up',
        includeUnassessed: false,
      );

      expect(saved.items.length, 2);
      expect(saved.items.first.itemId, 'chk-det-1');
      expect(saved.completedCount, 0);

      await controller.toggleFollowUpItem(saved.id, 'chk-det-1');
      await controller.updateFollowUpNote(
        saved.id,
        'chk-det-1',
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

    await tester.pumpWidget(LegalAwarenessApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Legal Awareness'), findsOneWidget);
    expect(find.text('Welcome to Legal Awareness'), findsOneWidget);
    expect(find.text('Start Assessment'), findsOneWidget);

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Personal Data Breach'), findsOneWidget);

    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();
    expect(find.text('Log Exact Discovery Time & Reporter'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('No Saved Follow-Up Plans Yet'), findsOneWidget);
  });
}
