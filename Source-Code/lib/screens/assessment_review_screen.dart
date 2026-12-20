import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'results_screen.dart';

/// Pre-submission review screen showing response summary and category status.
class AssessmentReviewScreen extends StatelessWidget {
  const AssessmentReviewScreen({
    super.key,
    required this.controller,
    required this.onJumpToQuestion,
    required this.onOpenSavedTab,
  });

  final AppController controller;
  final ValueChanged<int> onJumpToQuestion;
  final VoidCallback onOpenSavedTab;

  Future<void> _confirmAndSubmit(BuildContext context) async {
    final bool hasUnanswered = controller.unansweredCount > 0;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Submit Assessment?'),
          content: Text(
            hasUnanswered
                ? 'You still have ${controller.unansweredCount} unanswered question(s). '
                    'Submitting now will calculate results using your current responses. '
                    'You can still edit answers later.'
                : 'Submit your ${controller.totalCount} responses to view your '
                    'educational readiness summary and prioritized follow-up actions?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Edit Answers'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Submit Assessment'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    controller.markSubmitted();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ResultsScreen(
          controller: controller,
          onOpenSavedTab: onOpenSavedTab,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Review Assessment')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListenableBuilder(
            listenable: controller,
            builder: (BuildContext context, _) {
              final List<ChecklistItem> items = controller.allItems;

              return Column(
                children: <Widget>[
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.xxl,
                      ),
                      children: <Widget>[
                        SurfaceCard(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Response Summary (${controller.totalCount} Questions)',
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: <Widget>[
                                  PillBadge(
                                    label:
                                        '${controller.completedCount} Completed',
                                    color: AppTheme.statusComplete(b),
                                    icon: Icons.check_circle_outline_rounded,
                                  ),
                                  PillBadge(
                                    label:
                                        '${controller.notCompletedCount} Not Completed',
                                    color: AppTheme.statusMissing(b),
                                    icon: Icons.cancel_outlined,
                                  ),
                                  PillBadge(
                                    label:
                                        '${controller.notApplicableCount} Not Applicable',
                                    color: scheme.onSurfaceVariant,
                                    icon: Icons.remove_circle_outline_rounded,
                                  ),
                                  PillBadge(
                                    label:
                                        '${controller.unansweredCount} Unanswered',
                                    color: controller.unansweredCount > 0
                                        ? AppTheme.statusPartial(b)
                                        : scheme.outline,
                                    icon: Icons.help_outline_rounded,
                                  ),
                                ],
                              ),
                              if (controller.unansweredCount > 0) ...<Widget>[
                                const SizedBox(height: AppSpacing.md),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  decoration: BoxDecoration(
                                    color: AppTheme.statusPartial(b)
                                        .withAlpha(24),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Text(
                                    '${controller.unansweredCount} question(s) are still unanswered. '
                                    'Tap any question below to answer or change it before submitting.',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurface,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        const SectionHeader(
                          title: 'Category-Wise Summary',
                          subtitle: 'Tap any question to edit its response',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ...BreachPhase.values.map((BreachPhase phase) {
                          final List<ChecklistItem> phaseItems = items
                              .where((ChecklistItem i) => i.phase == phase)
                              .toList();
                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.md),
                            child: SurfaceCard(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    phase.fullTitle,
                                    style: textTheme.titleSmall?.copyWith(
                                      color: scheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  ...phaseItems.map((ChecklistItem item) {
                                    final int globalIndex = items.indexOf(item);
                                    final AssessmentStatus status =
                                        controller.statusFor(item.id);
                                    return InkWell(
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.sm),
                                      onTap: () {
                                        Navigator.of(context).pop();
                                        onJumpToQuestion(globalIndex);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                          horizontal: 4,
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: Text(
                                                'Q${globalIndex + 1}. ${item.title}',
                                                style: textTheme.bodyMedium,
                                              ),
                                            ),
                                            const SizedBox(
                                                width: AppSpacing.sm),
                                            PillBadge.status(context, status),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.edit_outlined,
                                              size: 16,
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      border: Border(
                        top: BorderSide(color: scheme.outlineVariant),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.edit_rounded),
                            label: const Text('Edit Answers'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _confirmAndSubmit(context),
                            icon: const Icon(Icons.check_circle_outline_rounded),
                            label: const Text('Submit Assessment'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
