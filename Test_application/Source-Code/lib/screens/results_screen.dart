import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/phase_progress_list.dart';
import '../widgets/readiness_gauge.dart';
import '../widgets/section_header.dart';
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
                  Text(
                    'Missing and partial actions are automatically ordered '
                    'by urgency (Critical → High → Medium) for offline tracking.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Checklist name',
                    ),
                  ),
                  if (controller.unassessedCount > 0) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    CheckboxListTile(
                      value: includeUnassessed,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Include ${controller.unassessedCount} unassessed item(s)',
                        style: Theme.of(context).textTheme.bodySmall,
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
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Assessment Results')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListenableBuilder(
            listenable: controller,
            builder: (BuildContext context, _) {
              final List<ChecklistItem> gaps = controller.prioritizedGaps;

              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: <Widget>[
                        ReadinessGauge(
                          score: controller.readinessScore,
                          label: controller.readinessLabel,
                          size: 124,
                          strokeWidth: 11,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          controller.readinessLabel,
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          gaps.isEmpty
                              ? 'Every checklist item is marked complete.'
                              : '${gaps.length} prioritized action(s) still need attention.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _CountTile(
                                label: 'Complete',
                                count: controller.completeCount,
                                color: AppTheme.statusComplete(b),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _CountTile(
                                label: 'Partial',
                                count: controller.partialCount,
                                color: AppTheme.statusPartial(b),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _CountTile(
                                label: 'Missing',
                                count: controller.missingCount,
                                color: AppTheme.statusMissing(b),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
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
                          const SizedBox(height: AppSpacing.lg),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _showSaveDialog(context),
                              icon: const Icon(Icons.bookmark_add_rounded),
                              label: const Text(
                                'Save Prioritized Follow-Up Checklist',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),
                  const SectionHeader(
                    title: 'Readiness by Phase',
                    subtitle: 'Breakdown across the 5 breach response stages',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PhaseProgressList(controller: controller),

                  const SizedBox(height: AppSpacing.xl),
                  SectionHeader(
                    title: 'Missing & Incomplete Actions (${gaps.length})',
                    subtitle: 'Ordered from highest urgency to lowest',
                  ),
                  const SizedBox(height: AppSpacing.md),

                  if (gaps.isEmpty)
                    SurfaceCard(
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.verified_rounded,
                            color: AppTheme.statusComplete(b),
                            size: 32,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'Great job! No missing or incomplete actions remain. '
                              'Remember to review your breach response plan regularly.',
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...gaps.map((ChecklistItem item) {
                      final AssessmentStatus status =
                          controller.statusFor(item.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: <Widget>[
                                  PillBadge.priority(context, item.priority),
                                  PillBadge.status(context, status),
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
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              );
            },
          ),
        ),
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
        color: color.withAlpha(isDark ? 36 : 20),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withAlpha(isDark ? 90 : 45)),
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
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
