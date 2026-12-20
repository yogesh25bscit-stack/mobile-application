import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import 'surface_card.dart';

/// Shared 5-phase breach readiness progress card used on Dashboard and Results.
class PhaseProgressList extends StatelessWidget {
  const PhaseProgressList({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: BreachPhase.values.map((BreachPhase phase) {
          final double progress = controller.phaseReadiness(phase);
          final int pct = (progress * 100).round();
          final bool isLast = phase == BreachPhase.prevention;
          final Color barColor = pct >= 80
              ? AppTheme.statusComplete(b)
              : scheme.secondary;

          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      phase.fullTitle,
                      style: textTheme.titleSmall,
                    ),
                    Text(
                      '$pct%',
                      style: textTheme.labelMedium?.copyWith(
                        color: pct >= 80 ? barColor : scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    color: barColor,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
