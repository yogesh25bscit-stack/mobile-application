import 'package:flutter_test/flutter_test.dart';
import 'package:legal_awareness/data/case_action_generator.dart';
import 'package:legal_awareness/models/breach_case.dart';
import 'package:legal_awareness/models/checklist_item.dart';

void main() {
  group('CaseActionGenerator', () {
    test('tailors bank/card and lost device actions with High priority first',
        () {
      final List<CaseAction> actions = CaseActionGenerator.generate(
        incidentType: IncidentType.lostDevice,
        exposedData: const <ExposedDataType>[
          ExposedDataType.bankCard,
          ExposedDataType.passwords,
        ],
        dataUnknown: false,
      );

      expect(actions.any((CaseAction a) => a.id == 'gen_lost_lock'), isTrue);
      expect(actions.any((CaseAction a) => a.id == 'gen_lost_sim'), isTrue);
      expect(actions.any((CaseAction a) => a.id == 'gen_data_bank'), isTrue);
      expect(actions.any((CaseAction a) => a.id == 'gen_data_pw_2fa'), isTrue);

      // Verify sorting: High before Medium before Low
      for (int i = 0; i < actions.length - 1; i++) {
        expect(
          actions[i].priority.sortOrder <= actions[i + 1].priority.sortOrder,
          isTrue,
        );
      }
      expect(actions.first.priority, ActionPriority.high);
      expect(actions.last.priority, ActionPriority.low);
    });

    test('gives useful high-priority check step when exposed data is unknown',
        () {
      final List<CaseAction> actions = CaseActionGenerator.generate(
        incidentType: IncidentType.notSure,
        exposedData: const <ExposedDataType>[ExposedDataType.unknown],
        dataUnknown: true,
      );

      final CaseAction scopeAction = actions.firstWhere(
        (CaseAction a) => a.id == 'gen_assess_scope',
      );
      expect(scopeAction.priority, ActionPriority.high);
      expect(scopeAction.title.toLowerCase(), contains('check what data'));
      expect(CaseActionGenerator.unknownDataChecks.length, greaterThanOrEqualTo(4));
    });
  });
}
