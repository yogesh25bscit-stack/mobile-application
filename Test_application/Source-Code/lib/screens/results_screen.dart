import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/readiness_gauge.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'saved_detail_screen.dart';

/// Displays assessment scores, phase breakdown, missing actions, and save flow.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.controller,
    required this.onOpenSavedTab,
  });

  final AppController controller;
  final VoidCallback onOpenSavedTab;

  Future<void> _showSaveDialog(BuildContext context) async {
    final DateTime now = DateTime.now();
    final String defaultName =
        'Follow-Up Plan (${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')})';
    final TextEditingController nameController =
        TextEditingController(text: defaultName);
    bool includeUnassessed = controller.unassessedCount > 0;

    final bool? shouldSave = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AlertDialog(
              title: const Text('Save Prioritized Checklist'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Missing and partial actions are automatically ordered '
                    'by urgency (Critical → High → Medium) for offline tracking.',
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Checklist name',
                    ),
                  ),
                  if (controller.unassessedCount > 0) ...<Widget>[
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      value: includeUnassessed,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Include ${controller.unassessedCount} unassessed item(s)',
                        style: const TextStyle(fontSize: 13),
                      ),
                      onChanged: (bool? v) {
                        setState(() => includeUnassessed = v ?? true);
                      },
                    ),
                  ],
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  icon: const Icon(Icons.bookmark_add_rounded, size: 18),
                  label: const Text('Save Plan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (shouldSave != true || !context.mounted) return;

    final SavedChecklist saved = await controller.savePrioritizedChecklist(
      title: nameController.text,
      includeUnassessed: includeUnassessed,
    );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved "${saved.title}" (${saved.items.length} actions).'),
      ),
    );
    onOpenSavedTab();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => SavedDetailScreen(
          controller: controller,
          checklistId: saved.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(title: const Text('Assessment Results')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (BuildContext context, _) {
          final List<ChecklistItem> gaps = controller.prioritizedGaps;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            children: <Widget>[
              // Score summary
              SurfaceCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: <Widget>[
                    ReadinessGauge(
                      score: controller.readinessScore,
                      label: controller.readinessLabel,
                      size: 124,
                      strokeWidth: 11,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.readinessLabel,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      gaps.isEmpty
                          ? 'Every checklist item is marked complete.'
                          : '${gaps.length} prioritized action(s) still need attention.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _CountTile(
                            label: 'Complete',
                            count: controller.completeCount,
                            color: AppTheme.statusComplete(b),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CountTile(
                            label: 'Partial',
                            count: controller.partialCount,
                            color: AppTheme.statusPartial(b),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CountTile(
                            label: 'Missing',
                            count: controller.missingCount,
                            color: AppTheme.statusMissing(b),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CountTile(
                            label: 'Pending',
                            count: controller.unassessedCount,
                            color: scheme.outline,
                          ),
                        ),
                      ],
                    ),
                    if (gaps.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _showSaveDialog(context),
                          icon: const Icon(Icons.bookmark_add_rounded),
                          label: const Text('Save Prioritized Follow-Up Checklist'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Text(
                'Readiness by Phase',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              SurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: BreachPhase.values.map((BreachPhase phase) {
                    final double value = controller.phaseReadiness(phase);
                    final int pct = (value * 100).round();
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: phase == BreachPhase.recover ? 0 : 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                phase.fullTitle,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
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
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: value,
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

              const SizedBox(height: 20),
              Text(
                'Missing & Incomplete Actions (${gaps.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),

              if (gaps.isEmpty)
                SurfaceCard(
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.verified_rounded,
                        color: AppTheme.statusComplete(b),
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Great job! No missing or incomplete actions remain. '
                          'Remember to review your breach response plan regularly.',
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...gaps.map((ChecklistItem item) {
                  final AssessmentStatus status = controller.statusFor(item.id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: <Widget>[
                              PillBadge.priority(context, item.priority),
                              PillBadge.status(context, status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 14.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.phase.label} • Target: ${item.dueWindow}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.description,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 38 : 22),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '$count',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
