import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../theme/app_theme.dart';

/// Compact semantic pill used for action priorities, phases, and statuses.
class PillBadge extends StatelessWidget {
  const PillBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  factory PillBadge.priority(BuildContext context, ActionPriority priority) {
    final Brightness b = Theme.of(context).brightness;
    final Color color;
    final IconData icon;
    switch (priority) {
      case ActionPriority.high:
        color = AppTheme.priorityHigh(b);
        icon = Icons.priority_high_rounded;
        break;
      case ActionPriority.medium:
        color = AppTheme.priorityMedium(b);
        icon = Icons.warning_amber_rounded;
        break;
      case ActionPriority.low:
        color = AppTheme.priorityLow(b);
        icon = Icons.info_outline_rounded;
        break;
    }
    return PillBadge(
      label: '${priority.label} Priority',
      color: color,
      icon: icon,
    );
  }

  factory PillBadge.status(BuildContext context, AssessmentStatus status) {
    final Brightness b = Theme.of(context).brightness;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color color;
    final IconData icon;
    switch (status) {
      case AssessmentStatus.completed:
        color = AppTheme.statusComplete(b);
        icon = Icons.check_circle_outline_rounded;
        break;
      case AssessmentStatus.notCompleted:
        color = AppTheme.statusMissing(b);
        icon = Icons.cancel_outlined;
        break;
      case AssessmentStatus.notApplicable:
        color = scheme.onSurfaceVariant;
        icon = Icons.remove_circle_outline_rounded;
        break;
      case AssessmentStatus.notAssessed:
        color = scheme.outline;
        icon = Icons.radio_button_unchecked_rounded;
        break;
    }
    return PillBadge(label: status.label, color: color, icon: icon);
  }

  factory PillBadge.neutral(
    BuildContext context,
    String label, {
    IconData? icon,
  }) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return PillBadge(
      label: label,
      color: scheme.onSurfaceVariant,
      icon: icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 38 : 20),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withAlpha(isDark ? 95 : 55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13.5, color: color),
            const SizedBox(width: 4.5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.15,
            ),
          ),
        ],
      ),
    );
  }
}
