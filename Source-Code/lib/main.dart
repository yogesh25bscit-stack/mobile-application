import 'package:flutter/material.dart';

import 'models/user_profile.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppController controller = AppController();
  await controller.init();
  runApp(LegalAwarenessApp(controller: controller));
}

/// Root widget for the Breachly Legal Awareness Flutter application.
class LegalAwarenessApp extends StatelessWidget {
  const LegalAwarenessApp({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'Legal Awareness',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          builder: (BuildContext context, Widget? child) {
            final MediaQueryData mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(controller.textScale.factor),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: controller.onboardingDone
              ? HomeShell(controller: controller)
              : OnboardingScreen(controller: controller),
        );
      },
    );
  }
}
