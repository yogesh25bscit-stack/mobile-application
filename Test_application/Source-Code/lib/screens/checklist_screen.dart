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
    final List<ChecklistItem> items = _visibleItems;

    return Column(
      children: <Widget>[
        // Progress strip
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${c.assessedCount} / ${c.totalCount} assessed '
                        '• ${c.readinessPercent}% ready',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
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
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: c.assessmentCompletionProgress,
                    minHeight: 7,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Phase filter chips
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedPhase == null,
                  onSelected: (_) => setState(() => _selectedPhase = null),
                ),
              ),
              ...BreachPhase.values.map((BreachPhase phase) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(phase.label),
                    selected: _selectedPhase == phase,
                    onSelected: (_) => setState(() => _selectedPhase = phase),
                  ),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: 6),

        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
            itemCount: items.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(height: 10),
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
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(
              top: BorderSide(color: scheme.outlineVariant.withAlpha(110)),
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
    final ChecklistItem item = widget.item;

    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PillBadge.priority(context, item.priority),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${item.phase.label} • ${item.dueWindow}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: TextStyle(
              fontSize: 15.2,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.description,
            style: TextStyle(
              fontSize: 13,
              height: 1.38,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),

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
              const SizedBox(width: 8),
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
              const SizedBox(width: 8),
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

          const SizedBox(height: 8),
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
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ),

          if (_showDetails) ...<Widget>[
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withAlpha(120),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Legal Rationale',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.rationale,
                    style: TextStyle(
                      fontSize: 12.6,
                      height: 1.35,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Action Steps',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...item.actionSteps.map(
                    (String step) => Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '•  ',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              step,
                              style: TextStyle(
                                fontSize: 12.6,
                                height: 1.32,
                                color: scheme.onSurface,
                              ),
                            ),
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
          ? activeColor.withAlpha(isDark ? 55 : 28)
          : scheme.surfaceContainerHighest.withAlpha(90),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? activeColor : scheme.outlineVariant.withAlpha(110),
          width: selected ? 1.5 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 18,
                color: selected ? activeColor : scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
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
