import 'package:flutter/material.dart';

import '../data/legal_content.dart';
import '../models/breach_case.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/legal_disclaimer_banner.dart';
import '../widgets/readiness_gauge.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'case_detail_screen.dart';
import 'new_case_screen.dart';

/// Home screen organized around the user's immediate problem:
/// "What do you need today?" with 3 big action cards, open cases,
/// top pending follow-ups, daily tip, and readiness gauge.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final AppController controller;
  final ValueChanged<int> onNavigateTab;

  Future<void> _startNewCase(BuildContext context) async {
    final BreachCase? created = await Navigator.of(context).push<BreachCase>(
      MaterialPageRoute<BreachCase>(
        builder: (_) => NewCaseScreen(controller: controller),
      ),
    );
    if (created != null && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CaseDetailScreen(
            controller: controller,
            caseId: created.id,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Brightness b = Theme.of(context).brightness;
    final int tipIndex = DateTime.now().day % LegalContent.quickTips.length;
    final String dailyTip = LegalContent.quickTips[tipIndex];
    final List<BreachCase> openCases = controller.openCases;
    final List<({BreachCase breachCase, CaseAction action})> pending =
        controller.topPendingActions.take(4).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        // Greeting + main question
        Text(
          'Hi ${controller.profile.displayName}',
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'What do you need today?',
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),

        // Streak & badges row
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            PillBadge(
              label: controller.streakDays <= 1
                  ? 'Day 1 of learning'
                  : '${controller.streakDays} days of learning',
              color: scheme.secondary,
              icon: Icons.local_fire_department_rounded,
            ),
            if (controller.hasPreparedBadge)
              PillBadge(
                label: 'Prepared (80%+)',
                color: AppTheme.statusComplete(b),
                icon: Icons.verified_rounded,
              ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        // Three big action cards
        _PrimaryPathCard(
          icon: Icons.shield_outlined,
          title: "I think I've been breached",
          subtitle: 'Answer 2 quick questions and get a step-by-step action plan.',
          color: AppTheme.priorityHigh(b),
          buttonLabel: 'Start a case',
          onTap: () => _startNewCase(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        _PrimaryPathCard(
          icon: Icons.checklist_rounded,
          title: 'Check my readiness',
          subtitle: controller.answeredCount == 0
              ? 'Take a 3-minute check across 7 safety areas.'
              : 'Continue (${controller.answeredCount}/${controller.totalCount} answered).',
          color: scheme.secondary,
          buttonLabel:
              controller.answeredCount == 0 ? 'Start check' : 'Continue check',
          onTap: () => onNavigateTab(2), // opens assessment in HomeShell
        ),
        const SizedBox(height: AppSpacing.sm),
        _PrimaryPathCard(
          icon: Icons.menu_book_rounded,
          title: 'I want to learn',
          subtitle: 'Plain-language definitions, glossary, and leaked-data guides.',
          color: scheme.primary,
          buttonLabel: 'Open Learn',
          onTap: () => onNavigateTab(1), // opens Learn in HomeShell
        ),

        const SizedBox(height: AppSpacing.xl),

        // Open Cases
        Row(
          children: <Widget>[
            Expanded(
              child: Text('Open Cases', style: textTheme.titleMedium),
            ),
            if (openCases.isNotEmpty)
              TextButton(
                onPressed: () => onNavigateTab(3), // opens My Cases in HomeShell
                child: const Text('See all'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (openCases.isEmpty)
          SurfaceCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.check_circle_outline_rounded,
                        color: AppTheme.statusComplete(b)),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        "No cases yet. You're all clear.",
                        style: textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Take the 3-minute readiness check to stay prepared.',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          ...openCases.take(3).map(
                (BreachCase c) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: SurfaceCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CaseDetailScreen(
                          controller: controller,
                          caseId: c.id,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(c.title, style: textTheme.titleSmall),
                            ),
                            Text(
                              '${c.progressPercent}%',
                              style: textTheme.labelMedium?.copyWith(
                                color: scheme.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: c.progress,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${c.pendingActionsCount} action(s) left • ${c.status.label}',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

        // Top pending actions across cases
        if (pending.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          Text('Top Pending Actions', style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          ...pending.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: SurfaceCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CaseDetailScreen(
                      controller: controller,
                      caseId: item.breachCase.id,
                    ),
                  ),
                ),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    PillBadge.priority(context, item.action.priority),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.action.title,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            item.breachCase.title,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          ),
        ],

        // Readiness gauge (when assessment exists)
        if (controller.answeredCount > 0) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          SurfaceCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: <Widget>[
                ReadinessGauge(
                  score: controller.readinessScore,
                  label: controller.readinessLabel,
                  size: 112,
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Readiness Score', style: textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        '${controller.completedCount} done • ${controller.notCompletedCount} missing',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton(
                        onPressed: () => onNavigateTab(2),
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        child: const Text('Review or update check'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: AppSpacing.lg),

        // Daily tip
        SurfaceCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.lightbulb_rounded, color: AppTheme.priorityMedium(b)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Daily Awareness Tip', style: textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      dailyTip,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),
        const LegalDisclaimerBanner(),
      ],
    );
  }
}

class _PrimaryPathCard extends StatelessWidget {
  const _PrimaryPathCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.buttonLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: SurfaceCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: <Widget>[
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withAlpha(28),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.arrow_forward_rounded, color: color),
          ],
        ),
      ),
    );
  }
}
