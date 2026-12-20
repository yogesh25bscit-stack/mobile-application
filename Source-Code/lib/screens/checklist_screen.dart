import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'assessment_review_screen.dart';

/// Guided step-by-step Data Breach Response Checklist assessment.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({
    super.key,
    required this.controller,
    required this.onOpenSavedTab,
  });

  final AppController controller;
  final VoidCallback onOpenSavedTab;

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  int _currentIndex = 0;
  bool _showGuidance = false;

  void _goToQuestion(int index) {
    final int total = widget.controller.allItems.length;
    if (index < 0 || index >= total) return;
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _confirmReset() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Assessment?'),
          content: const Text(
            'This clears your current answers in this assessment. '
            'Saved follow-up plans will remain intact.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await widget.controller.resetAssessment();
      if (mounted) {
        setState(() => _currentIndex = 0);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Assessment answers cleared.')),
        );
      }
    }
  }

  Future<void> _showGuidanceDialog(ChecklistItem item) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final TextTheme textTheme = Theme.of(dialogContext).textTheme;
        return AlertDialog(
          title: const Text('Question Guidance'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(item.title, style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(item.guidance, style: textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'PRACTICAL STEPS',
                  style: textTheme.labelSmall?.copyWith(
                    color: Theme.of(dialogContext).colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 6),
                ...item.actionSteps.map(
                  (String step) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text('•  '),
                        Expanded(child: Text(step, style: textTheme.bodySmall)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Got it'),
            ),
          ],
        );
      },
    );
  }

  void _openReview() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => AssessmentReviewScreen(
          controller: widget.controller,
          onJumpToQuestion: _goToQuestion,
          onOpenSavedTab: widget.onOpenSavedTab,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppController c = widget.controller;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<ChecklistItem> items = c.allItems;
    final ChecklistItem current = items[_currentIndex];
    final AssessmentStatus currentStatus = c.statusFor(current.id);

    return Column(
      children: <Widget>[
        // Top progress & question counter
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: SurfaceCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Question ${_currentIndex + 1} of ${items.length} '
                        '• ${c.answeredCount} answered',
                        style: textTheme.titleSmall,
                      ),
                    ),
                    if (c.answeredCount > 0)
                      TextButton(
                        onPressed: _confirmReset,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 32),
                        ),
                        child: const Text('Reset'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: c.assessmentCompletionProgress,
                    minHeight: 7,
                    color: scheme.secondary,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Compact question jumper dots/pills showing unanswered vs answered
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List<Widget>.generate(items.length, (int i) {
                      final AssessmentStatus s = c.statusFor(items[i].id);
                      final bool isCurrent = i == _currentIndex;
                      final Color dotColor;
                      switch (s) {
                        case AssessmentStatus.completed:
                          dotColor = AppTheme.statusComplete(b);
                          break;
                        case AssessmentStatus.notCompleted:
                          dotColor = AppTheme.statusMissing(b);
                          break;
                        case AssessmentStatus.notApplicable:
                          dotColor = scheme.outline;
                          break;
                        case AssessmentStatus.notAssessed:
                          dotColor = scheme.surfaceContainerHighest;
                          break;
                      }
                      final bool answered = s.isAnswered;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          onTap: () => _goToQuestion(i),
                          child: Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isCurrent
                                  ? scheme.primary
                                  : (answered
                                      ? dotColor.withAlpha(38)
                                      : scheme.surfaceContainerHighest),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.sm),
                              border: Border.all(
                                color: isCurrent
                                    ? scheme.primary
                                    : (answered
                                        ? dotColor
                                        : scheme.outlineVariant),
                                width: isCurrent ? 1.8 : 1.0,
                              ),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isCurrent
                                    ? scheme.onPrimary
                                    : (answered
                                        ? dotColor
                                        : scheme.onSurfaceVariant),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Main active question card
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: SurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            PillBadge(
                              label: current.phase.fullTitle,
                              color: scheme.secondary,
                            ),
                            if (!currentStatus.isAnswered)
                              PillBadge(
                                label: 'Unanswered',
                                color: AppTheme.statusPartial(b),
                                icon: Icons.help_outline_rounded,
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.info_outline_rounded),
                        tooltip: 'View question guidance',
                        onPressed: () => _showGuidanceDialog(current),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    current.question,
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    current.guidance,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // 3 clear response options
                  _ResponseChoiceTile(
                    label: 'Completed',
                    subtitle: 'This action is already in place or done.',
                    icon: Icons.check_circle_outline_rounded,
                    selected: currentStatus == AssessmentStatus.completed,
                    activeColor: AppTheme.statusComplete(b),
                    onTap: () => c.setStatus(
                      current.id,
                      AssessmentStatus.completed,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _ResponseChoiceTile(
                    label: 'Not Completed',
                    subtitle:
                        'Not done yet — will be added to your follow-up checklist.',
                    icon: Icons.cancel_outlined,
                    selected: currentStatus == AssessmentStatus.notCompleted,
                    activeColor: AppTheme.statusMissing(b),
                    onTap: () => c.setStatus(
                      current.id,
                      AssessmentStatus.notCompleted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _ResponseChoiceTile(
                    label: 'Not Applicable',
                    subtitle:
                        'Does not apply to this situation (excluded from missing actions).',
                    icon: Icons.remove_circle_outline_rounded,
                    selected: currentStatus == AssessmentStatus.notApplicable,
                    activeColor: scheme.onSurfaceVariant,
                    onTap: () => c.setStatus(
                      current.id,
                      AssessmentStatus.notApplicable,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showGuidance = !_showGuidance),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    icon: Icon(
                      _showGuidance
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                    ),
                    label: Text(
                      _showGuidance
                          ? 'Hide practical steps'
                          : 'Show practical steps',
                    ),
                  ),
                  if (_showGuidance) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: current.actionSteps.map((String step) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '•  ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.secondary,
                                  ),
                                ),
                                Expanded(
                                  child: Text(step, style: textTheme.bodySmall),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),

        // Bottom Previous / Next / Review bar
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
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _currentIndex > 0
                      ? () => _goToQuestion(_currentIndex - 1)
                      : null,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Previous'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (_currentIndex < items.length - 1)
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _goToQuestion(_currentIndex + 1),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Next'),
                  ),
                )
              else
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _openReview,
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Review & Submit'),
                  ),
                ),
              const SizedBox(width: AppSpacing.sm),
              IconButton.outlined(
                onPressed: _openReview,
                tooltip: 'Review all answers',
                icon: const Icon(Icons.fact_check_outlined),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResponseChoiceTile extends StatelessWidget {
  const _ResponseChoiceTile({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: selected
          ? activeColor.withAlpha(isDark ? 42 : 20)
          : scheme.surfaceContainerHighest.withAlpha(isDark ? 100 : 140),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: selected ? activeColor : scheme.outlineVariant,
          width: selected ? 1.6 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: 22,
                color: selected ? activeColor : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: textTheme.titleSmall?.copyWith(
                        color: selected ? activeColor : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_rounded, size: 20, color: activeColor),
            ],
          ),
        ),
      ),
    );
  }
}
