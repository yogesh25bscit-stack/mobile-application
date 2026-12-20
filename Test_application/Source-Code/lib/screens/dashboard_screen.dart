import 'package:flutter/material.dart';

import '../data/legal_content.dart';
import '../models/checklist_item.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/legal_disclaimer_banner.dart';
import '../widgets/readiness_gauge.dart';
import '../widgets/surface_card.dart';
import 'results_screen.dart';

/// Home overview displaying readiness score, quick actions, and response steps.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final AppController controller;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final int tipIndex =
        DateTime.now().day % LegalContent.quickTips.length;
    final String dailyTip = LegalContent.quickTips[tipIndex];

    final int actionNeeded =
        controller.missingCount + controller.partialCount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: <Widget>[
        // Readiness Hero Card
        SurfaceCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  ReadinessGauge(
                    score: controller.readinessScore,
                    label: controller.readinessLabel,
                    size: 102,
                    strokeWidth: 9,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'BREACH READINESS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          controller.readinessLabel,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${controller.assessedCount} of ${controller.totalCount} actions assessed',
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            _MiniStatChip(
                              label: '${controller.completeCount} Done',
                              color: AppTheme.statusComplete(b),
                            ),
                            _MiniStatChip(
                              label: '$actionNeeded Gaps',
                              color: actionNeeded > 0
                                  ? AppTheme.statusMissing(b)
                                  : scheme.outline,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => onNavigateTab(2),
                    icon: Icon(
                      controller.assessedCount == 0
                          ? Icons.play_arrow_rounded
                          : Icons.edit_note_rounded,
                    ),
                    label: Text(
                      controller.assessedCount == 0
                          ? 'Start Assessment'
                          : 'Continue Checklist',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) => ResultsScreen(
                            controller: controller,
                            onOpenSavedTab: () => onNavigateTab(3),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.analytics_outlined),
                    label: const Text('View Results'),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),

        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.48,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: <Widget>[
            _QuickActionTile(
              icon: Icons.menu_book_rounded,
              title: 'Learn Basics',
              subtitle: 'Definitions & rights',
              color: scheme.primary,
              onTap: () => onNavigateTab(1),
            ),
            _QuickActionTile(
              icon: Icons.checklist_rounded,
              title: 'Checklist',
              subtitle: '${controller.totalCount} response steps',
              color: AppTheme.priorityMedium(b),
              onTap: () => onNavigateTab(2),
            ),
            _QuickActionTile(
              icon: Icons.warning_amber_rounded,
              title: 'Missing Actions',
              subtitle: '${controller.prioritizedGaps.length} to review',
              color: AppTheme.statusPartial(b),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => ResultsScreen(
                      controller: controller,
                      onOpenSavedTab: () => onNavigateTab(3),
                    ),
                  ),
                );
              },
            ),
            _QuickActionTile(
              icon: Icons.bookmark_added_rounded,
              title: 'Saved Plans',
              subtitle: '${controller.savedChecklists.length} saved',
              color: AppTheme.statusComplete(b),
              onTap: () => onNavigateTab(3),
            ),
          ],
        ),

        const SizedBox(height: 20),

        Text(
          '5-Step Response Roadmap',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),

        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            children: BreachPhase.values.map((BreachPhase phase) {
              final double progress = controller.phaseReadiness(phase);
              final int pct = (progress * 100).round();
              final bool isLast = phase == BreachPhase.recover;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          phase.fullTitle,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          '$pct%',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        SurfaceCard(
          backgroundColor: scheme.primaryContainer.withAlpha(110),
          borderColor: scheme.primary.withAlpha(60),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.lightbulb_outline_rounded,
                  color: scheme.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Awareness Tip',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dailyTip,
                      style: TextStyle(
                        fontSize: 13.2,
                        height: 1.4,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        const LegalDisclaimerBanner(),
      ],
    );
  }
}

class _MiniStatChip extends StatelessWidget {
  const _MiniStatChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 42 : 24),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(isDark ? 48 : 26),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
