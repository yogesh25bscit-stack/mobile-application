import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../theme/app_theme.dart';

/// Compact semantic pill used for action priorities and assessment statuses.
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
      case ActionPriority.critical:
        color = AppTheme.priorityCritical(b);
        icon = Icons.priority_high_rounded;
        break;
      case ActionPriority.high:
        color = AppTheme.priorityHigh(b);
        icon = Icons.warning_amber_rounded;
        break;
      case ActionPriority.medium:
        color = AppTheme.priorityMedium(b);
        icon = Icons.info_outline_rounded;
        break;
    }
    return PillBadge(label: priority.label, color: color, icon: icon);
  }

  factory PillBadge.status(BuildContext context, AssessmentStatus status) {
    final Brightness b = Theme.of(context).brightness;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color color;
    final IconData icon;
    switch (status) {
      case AssessmentStatus.complete:
        color = AppTheme.statusComplete(b);
        icon = Icons.check_circle_outline_rounded;
        break;
      case AssessmentStatus.partial:
        color = AppTheme.statusPartial(b);
        icon = Icons.timelapse_rounded;
        break;
      case AssessmentStatus.missing:
        color = AppTheme.statusMissing(b);
        icon = Icons.error_outline_rounded;
        break;
      case AssessmentStatus.notAssessed:
        color = scheme.outline;
        icon = Icons.radio_button_unchecked_rounded;
        break;
    }
    return PillBadge(label: status.label, color: color, icon: icon);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 42 : 24),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withAlpha(isDark ? 105 : 70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
