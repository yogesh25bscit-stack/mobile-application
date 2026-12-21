import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import 'saved_checklists_screen.dart';

/// My Cases tab (Phase 1 placeholder wired to existing saved plans;
/// replaced with full case list + filter chips + FAB in Phase 3).
class CasesScreen extends StatelessWidget {
  const CasesScreen({
    super.key,
    required this.controller,
    required this.onStartAssessment,
  });

  final AppController controller;
  final VoidCallback onStartAssessment;

  @override
  Widget build(BuildContext context) {
    return SavedChecklistsScreen(
      controller: controller,
      onStartAssessment: onStartAssessment,
    );
  }
}
