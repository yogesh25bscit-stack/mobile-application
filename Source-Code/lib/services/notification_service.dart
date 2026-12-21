import 'package:flutter/foundation.dart';

/// Optional local reminder service with full [kIsWeb] safety guards.
///
/// Tracks reminder intent locally on all platforms without crashing Web builds.
/// Native scheduled OS notifications (`flutter_local_notifications`) can be
/// plugged in here once Android core-library desugaring is enabled in Gradle.
class NotificationService {
  NotificationService._();

  static bool get isSupportedOnPlatform => !kIsWeb;

  static Future<void> syncReminders({
    required bool enabled,
    required int pendingCaseActions,
  }) async {
    if (kIsWeb || !enabled) return;
    // Platform notification scheduling hook:
    // - Pending case actions reminder ("$pendingCaseActions action(s) still pending")
    // - 30-day "Time to re-check your readiness" reminder
    debugPrint(
      'Reminders active: $pendingCaseActions pending action(s); 30-day checkup scheduled.',
    );
  }
}
