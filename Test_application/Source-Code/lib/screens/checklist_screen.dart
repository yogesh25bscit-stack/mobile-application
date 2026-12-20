import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'results_screen.dart';

/// Interactive data breach response checklist assessment grouped by phase.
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
  BreachPhase? _selectedPhase;

  List<ChecklistItem> get _visibleItems {
    if (_selectedPhase == null) return widget.controller.allItems;
    return widget.controller.allItems
        .where((ChecklistItem item) => item.phase == _selectedPhase)
        .toList();
  }

  Future<void> _confirmReset() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Assessment?'),
          content: const Text(
            'This clears your current ratings in this checklist. '
            'Your saved follow-up plans will remain intact.',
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Assessment ratings cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppController c = widget.controller;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = scheme.brightness == Brightness.dark;
    final List<ChecklistItem> items = _visibleItems;
    final Color selectedLabelColor =
        isDark ? scheme.onPrimaryContainer : Colors.white;

    return Column(
      children: <Widget>[
        // Progress strip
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
                        '${c.assessedCount} / ${c.totalCount} assessed '
                        '• ${c.readinessPercent}% ready',
                        style: textTheme.titleSmall,
                      ),
                    ),
                    if (c.assessedCount > 0)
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
              ],
            ),
          ),
        ),

        // Phase filter chips
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  label: const Text('All'),
                  labelStyle: textTheme.labelMedium?.copyWith(
                    color: _selectedPhase == null
                        ? selectedLabelColor
                        : scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  selected: _selectedPhase == null,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedPhase = null),
                ),
              ),
              ...BreachPhase.values.map((BreachPhase phase) {
                final bool selected = _selectedPhase == phase;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(phase.label),
                    labelStyle: textTheme.labelMedium?.copyWith(
                      color: selected ? selectedLabelColor : scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    selected: selected,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedPhase = phase),
                  ),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.xs),

        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            itemCount: items.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              final ChecklistItem item = items[index];
              return _ChecklistAssessmentCard(
                item: item,
                status: c.statusFor(item.id),
                onStatusChanged: (AssessmentStatus next) =>
                    c.setStatus(item.id, next),
              );
            },
          ),
        ),

        // Bottom results bar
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
          child: FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => ResultsScreen(
                    controller: c,
                    onOpenSavedTab: widget.onOpenSavedTab,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.analytics_outlined),
            label: Text(
              'View Assessment Results (${c.prioritizedGaps.length} gaps)',
            ),
          ),
        ),
      ],
    );
  }
}

class _ChecklistAssessmentCard extends StatefulWidget {
  const _ChecklistAssessmentCard({
    required this.item,
    required this.status,
    required this.onStatusChanged,
  });

  final ChecklistItem item;
  final AssessmentStatus status;
  final ValueChanged<AssessmentStatus> onStatusChanged;

  @override
  State<_ChecklistAssessmentCard> createState() =>
      _ChecklistAssessmentCardState();
}

class _ChecklistAssessmentCardState extends State<_ChecklistAssessmentCard> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ChecklistItem item = widget.item;

    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PillBadge.priority(context, item.priority),
              PillBadge.neutral(
                context,
                '${item.phase.label} • ${item.dueWindow}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(item.title, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            item.description,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),

          // Three clear assessment buttons
          Row(
            children: <Widget>[
              Expanded(
                child: _StatusOptionButton(
                  label: 'Complete',
                  icon: Icons.check_circle_outline_rounded,
                  selected: widget.status == AssessmentStatus.complete,
                  activeColor: AppTheme.statusComplete(b),
                  onTap: () => widget.onStatusChanged(
                    widget.status == AssessmentStatus.complete
                        ? AssessmentStatus.notAssessed
                        : AssessmentStatus.complete,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatusOptionButton(
                  label: 'Partial',
                  icon: Icons.timelapse_rounded,
                  selected: widget.status == AssessmentStatus.partial,
                  activeColor: AppTheme.statusPartial(b),
                  onTap: () => widget.onStatusChanged(
                    widget.status == AssessmentStatus.partial
                        ? AssessmentStatus.notAssessed
                        : AssessmentStatus.partial,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatusOptionButton(
                  label: 'Missing',
                  icon: Icons.error_outline_rounded,
                  selected: widget.status == AssessmentStatus.missing,
                  activeColor: AppTheme.statusMissing(b),
                  onTap: () => widget.onStatusChanged(
                    widget.status == AssessmentStatus.missing
                        ? AssessmentStatus.notAssessed
                        : AssessmentStatus.missing,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _showDetails = !_showDetails),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                minimumSize: const Size(0, 30),
              ),
              icon: Icon(
                _showDetails
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 18,
              ),
              label: Text(
                _showDetails ? 'Hide guidance' : 'Why & how to complete',
                style: const TextStyle(fontSize: 12.8),
              ),
            ),
          ),

          if (_showDetails) ...<Widget>[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'LEGAL RATIONALE',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(item.rationale, style: textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'ACTION STEPS',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...item.actionSteps.map(
                    (String step) => Padding(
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
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusOptionButton extends StatelessWidget {
  const _StatusOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: selected
          ? activeColor.withAlpha(isDark ? 45 : 24)
          : scheme.surfaceContainerHighest.withAlpha(isDark ? 120 : 170),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(
          color: selected ? activeColor : scheme.outlineVariant,
          width: selected ? 1.5 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 18,
                color: selected ? activeColor : scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.8,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? activeColor : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
