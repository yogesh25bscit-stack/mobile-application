import 'package:flutter/material.dart';

import '../data/legal_content.dart';
import '../models/saved_checklist.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/legal_disclaimer_banner.dart';
import '../widgets/phase_progress_list.dart';
import '../widgets/readiness_gauge.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'results_screen.dart';
import 'saved_detail_screen.dart';

/// Home dashboard with welcome hero, quick navigation, progress, and recent plans.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final AppController controller;
  final ValueChanged<int> onNavigateTab;

  String _shortDate(DateTime dt) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final String day = dt.day.toString().padLeft(2, '0');
    return '$day ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int tipIndex = DateTime.now().day % LegalContent.quickTips.length;
    final String dailyTip = LegalContent.quickTips[tipIndex];
    final int actionNeeded = controller.missingCount + controller.partialCount;
    final List<SavedChecklist> recentSaved =
        controller.savedChecklists.take(2).toList();
    final int totalPendingFollowUps = controller.savedChecklists.fold<int>(
      0,
      (int sum, SavedChecklist list) => sum + list.pendingCount,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        // 1 & 2 & 3. Welcome Section + Intro + Prominent Start Assessment CTA
        SurfaceCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      Icons.shield_rounded,
                      color: scheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'BREACHLY • DATA BREACH AWARENESS',
                          style: textTheme.labelSmall?.copyWith(
                            color: scheme.secondary,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Welcome to Legal Awareness',
                          style: textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Understand key data breach terms, rights, and responsibilities, '
                'assess your response readiness, and save a prioritized '
                'follow-up checklist.',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => onNavigateTab(2),
                  icon: Icon(
                    controller.assessedCount == 0
                        ? Icons.play_arrow_rounded
                        : Icons.edit_note_rounded,
                  ),
                  label: Text(
                    controller.assessedCount == 0
                        ? 'Start Assessment'
                        : 'Continue Assessment (${controller.assessedCount}/${controller.totalCount})',
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.xl),

        // 4 & 5. Learn About Data Breaches & Data Breach Response Guide
        const SectionHeader(
          title: 'Explore Awareness & Guidance',
          subtitle: 'Beginner-friendly legal concepts and response steps',
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool twoColumns = constraints.maxWidth >= 560;
            final Widget learnCard = _FeatureNavCard(
              icon: Icons.menu_book_rounded,
              title: 'Learn About Data Breaches',
              description:
                  'Plain-English definitions, individual rights, and duties.',
              actionLabel: 'Open Learning Hub',
              color: scheme.primary,
              onTap: () => onNavigateTab(1),
            );
            final Widget guideCard = _FeatureNavCard(
              icon: Icons.alt_route_rounded,
              title: 'Data Breach Response Guide',
              description:
                  'Step-by-step response workflow from detection to recovery.',
              actionLabel: 'View Response Guide',
              color: scheme.secondary,
              onTap: () => onNavigateTab(1),
            );

            if (twoColumns) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: learnCard),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: guideCard),
                ],
              );
            }
            return Column(
              children: <Widget>[
                learnCard,
                const SizedBox(height: AppSpacing.md),
                guideCard,
              ],
            );
          },
        ),

        const SizedBox(height: AppSpacing.xl),

        // 6. Assessment Progress Summary
        SectionHeader(
          title: 'Assessment Progress Summary',
          subtitle: 'Educational readiness overview from your checklist',
          trailing: TextButton(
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
            child: const Text('View Results'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SurfaceCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: <Widget>[
              ReadinessGauge(
                score: controller.readinessScore,
                label: controller.readinessLabel,
                size: 98,
                strokeWidth: 9,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'BREACH READINESS',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.secondary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      controller.readinessLabel,
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${controller.assessedCount} of ${controller.totalCount} actions assessed',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        PillBadge(
                          label: '${controller.completeCount} Done',
                          color: AppTheme.statusComplete(b),
                          icon: Icons.check_circle_outline_rounded,
                        ),
                        PillBadge(
                          label: '$actionNeeded Gaps',
                          color: actionNeeded > 0
                              ? AppTheme.statusMissing(b)
                              : scheme.outline,
                          icon: Icons.flag_outlined,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PhaseProgressList(controller: controller),

        const SizedBox(height: AppSpacing.xl),

        // 7 & 8. Recently Saved Assessments & Pending Follow-Up Actions
        SectionHeader(
          title: 'Pending Follow-Up & Saved Plans',
          subtitle: totalPendingFollowUps > 0
              ? '$totalPendingFollowUps pending action(s) across saved plans'
              : 'Save a follow-up plan from your results to track offline',
          trailing: TextButton(
            onPressed: () => onNavigateTab(3),
            child: const Text('See All'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        if (recentSaved.isEmpty)
          SurfaceCard(
            onTap: () => onNavigateTab(2),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    Icons.bookmark_add_outlined,
                    color: scheme.secondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'No saved follow-up checklists yet',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Complete the assessment and save your prioritized '
                        'actions to track progress here.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          )
        else
          ...recentSaved.map((SavedChecklist list) {
            final int pct = (list.completionProgress * 100).round();
            final bool allDone = list.pendingCount == 0;
            final Color badgeColor =
                allDone ? AppTheme.statusComplete(b) : AppTheme.statusPartial(b);
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: SurfaceCard(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => SavedDetailScreen(
                        controller: controller,
                        checklistId: list.id,
                      ),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            list.title,
                            style: textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        PillBadge(
                          label: allDone
                              ? 'Completed'
                              : '${list.pendingCount} pending',
                          color: badgeColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Updated ${_shortDate(list.updatedAt)} • $pct% done',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: list.completionProgress,
                        minHeight: 6,
                        color: badgeColor,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

        const SizedBox(height: AppSpacing.md),

        SurfaceCard(
          backgroundColor: scheme.secondaryContainer.withAlpha(90),
          borderColor: scheme.secondary.withAlpha(70),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: scheme.secondary.withAlpha(30),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  Icons.lightbulb_outline_rounded,
                  color: scheme.secondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Awareness Tip',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(dailyTip, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg),
        const LegalDisclaimerBanner(),
      ],
    );
  }
}

class _FeatureNavCard extends StatelessWidget {
  const _FeatureNavCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withAlpha(isDark ? 42 : 22),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(description, style: textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Text(
                actionLabel,
                style: textTheme.labelLarge?.copyWith(
                  color: color,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, size: 16, color: color),
            ],
          ),
        ],
      ),
    );
  }
}
