import 'package:flutter_test/flutter_test.dart';
import 'package:legal_awareness/main.dart';
import 'package:legal_awareness/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('shows onboarding on first launch and Skip opens Home',
      (WidgetTester tester) async {
    final AppController controller = AppController();
    await controller.init();

    expect(controller.onboardingDone, isFalse);

    await tester.pumpWidget(LegalAwarenessApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(controller.onboardingDone, isTrue);
    expect(find.text('What do you need today?'), findsOneWidget);
    expect(find.text("I think I've been breached"), findsOneWidget);
  });
}
