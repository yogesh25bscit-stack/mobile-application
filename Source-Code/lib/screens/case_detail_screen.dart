import 'package:flutter/material.dart';

import '../data/case_action_generator.dart';
import '../models/breach_case.dart';
import '../models/checklist_item.dart';
import '../services/pdf_report_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';

/// Full tracker for a single [BreachCase]: status, progress bar, editable
/// exposed data, action checklist, notes, evidence notes, timeline, and PDF.
class CaseDetailScreen extends StatelessWidget {
  const CaseDetailScreen({
    super.key,
    required this.controller,
    required this.caseId,
  });

  final AppController controller;
  final String caseId;

  String _formatDateTime(DateTime dt) {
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
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    return '$day ${months[dt.month - 1]} ${dt.year}, $hh:$mm';
  }

  Color _statusColor(CaseStatus status, Brightness b) {
    switch (status) {
      case CaseStatus.open:
        return AppTheme.priorityHigh(b);
      case CaseStatus.inProgress:
        return AppTheme.priorityMedium(b);
      case CaseStatus.resolved:
        return AppTheme.statusComplete(b);
    }
  }

  Future<void> _showAddTextDialog(
    BuildContext context, {
    required String title,
    required String hint,
    required Future<void> Function(String text) onSave,
  }) async {
    final TextEditingController textCtrl = TextEditingController();
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: textCtrl,
          maxLines: 3,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(textCtrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textCtrl.dispose();
    if (result != null && result.isNotEmpty) {
      await onSave(result);
    }
  }

  Future<void> _showEditExposedDataDialog(
    BuildContext context,
    BreachCase c,
  ) async {
    final Set<ExposedDataType> chosen = Set<ExposedDataType>.from(c.exposedData);
    final bool? save = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setLocal) => AlertDialog(
          title: const Text('Update exposed data'),
          content: SingleChildScrollView(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ExposedDataType.values.map((ExposedDataType type) {
                final bool selected = chosen.contains(type);
                return FilterChip(
                  label: Text(type.label),
                  selected: selected,
                  onSelected: (_) {
                    setLocal(() {
                      if (type == ExposedDataType.unknown) {
                        chosen
                          ..clear()
                          ..add(ExposedDataType.unknown);
                      } else {
                        chosen.remove(ExposedDataType.unknown);
                        if (selected) {
                          chosen.remove(type);
                        } else {
                          chosen.add(type);
                        }
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );

    if (save == true) {
      final List<ExposedDataType> list = chosen.isEmpty
          ? <ExposedDataType>[ExposedDataType.unknown]
          : chosen.toList();
      final bool isUnknown = list.contains(ExposedDataType.unknown);
      await controller.updateCaseExposedData(c.id, list, isUnknown);
    }
  }

  void _showExplanationSheet(BuildContext context, CaseAction action) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext ctx) {
        final TextTheme textTheme = Theme.of(ctx).textTheme;
        final ColorScheme scheme = Theme.of(ctx).colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'IN SIMPLE WORDS',
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.secondary,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 6),
              Text(action.title, style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              Text(action.explanation, style: textTheme.bodyLarge),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Priority (${action.priority.label}): ${action.priorityReason}',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, BreachCase c) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Delete this case?'),
        content: Text(
          'This will permanently remove "${c.title}" and its notes from this device.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteCase(c.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final BreachCase? c = controller.findCaseById(caseId);
        if (c == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Case')),
            body: const Center(child: Text('This case was removed.')),
          );
        }

        final Brightness b = Theme.of(context).brightness;
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final TextTheme textTheme = Theme.of(context).textTheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(c.title, overflow: TextOverflow.ellipsis),
            actions: <Widget>[
              IconButton(
                icon: const Icon(Icons.picture_as_pdf_outlined),
                tooltip: 'Export case summary PDF',
                onPressed: () => PdfReportService.shareCaseReport(c),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: 'Delete case',
                onPressed: () => _confirmDelete(context, c),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  // Summary + status + progress
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            PillBadge(
                              label: c.status.label,
                              color: _statusColor(c.status, b),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                c.incidentType.label,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          '${c.completedActionsCount} of ${c.actions.length} actions done (${c.progressPercent}%)',
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: c.progress,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          children: CaseStatus.values.map((CaseStatus s) {
                            return ChoiceChip(
                              label: Text(s.label),
                              selected: c.status == s,
                              onSelected: (_) =>
                                  controller.updateCaseStatus(c.id, s),
                            );
                          }).toList(),
                        ),
                        if (c.status != CaseStatus.resolved) ...<Widget>[
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () async {
                                    await controller.updateCaseStatus(
                                        c.id, CaseStatus.resolved);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Case marked resolved. You can export the PDF summary anytime.',
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.task_alt_rounded),
                                  label: const Text('Resolve Case'),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    PdfReportService.shareCaseReport(c),
                                icon: const Icon(Icons.picture_as_pdf_rounded),
                                label: const Text('PDF'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Exposed data
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'Exposed Data',
                                style: textTheme.titleSmall,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  _showEditExposedDataDialog(context, c),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: const Text('Edit'),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: c.exposedData
                              .map(
                                (ExposedDataType e) => Chip(
                                  label: Text(e.label),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Actions
                  Text('Action Plan', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  ...c.sortedActions.map((CaseAction action) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: SurfaceCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Checkbox(
                              value: action.done,
                              onChanged: (_) => controller.toggleCaseAction(
                                  c.id, action.id),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      PillBadge.priority(
                                          context, action.priority),
                                      const SizedBox(width: 6),
                                      Text(
                                        CaseActionGenerator.stepLabel(
                                            action.stepKey),
                                        style: textTheme.labelSmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    action.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      decoration: action.done
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    action.why,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _showExplanationSheet(context, action),
                                    icon: const Icon(
                                        Icons.help_outline_rounded,
                                        size: 16),
                                    label:
                                        const Text("I don't understand this"),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(48, 34),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: AppSpacing.lg),

                  // Notes
                  Row(
                    children: <Widget>[
                      Expanded(
                          child: Text('Notes', style: textTheme.titleMedium)),
                      TextButton.icon(
                        onPressed: () => _showAddTextDialog(
                          context,
                          title: 'Add a note',
                          hint: 'Write what happened or who you contacted...',
                          onSave: (String text) =>
                              controller.addCaseNote(c.id, text),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add note'),
                      ),
                    ],
                  ),
                  if (c.notes.isEmpty)
                    Text(
                      'No notes yet.',
                      style: textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    )
                  else
                    ...c.notes.map(
                      (String n) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Text(n, style: textTheme.bodyMedium),
                        ),
                      ),
                    ),

                  const SizedBox(height: AppSpacing.lg),

                  // Evidence notes
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text('Evidence Notes',
                            style: textTheme.titleMedium),
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddTextDialog(
                          context,
                          title: 'Add evidence note',
                          hint:
                              'e.g., Screenshot saved of phishing SMS from +91-...',
                          onSave: (String text) =>
                              controller.addCaseEvidence(c.id, text),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  if (c.evidence.isEmpty)
                    Text(
                      'No evidence notes yet. Save short text details like dates, phone numbers, or alert references.',
                      style: textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    )
                  else
                    ...c.evidence.map(
                      (String e) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.description_outlined,
                                  size: 18, color: scheme.secondary),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                  child: Text(e, style: textTheme.bodyMedium)),
                            ],
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: AppSpacing.lg),

                  // Timeline
                  Text('Timeline', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  if (c.events.isEmpty)
                    Text(
                      'No events recorded yet.',
                      style: textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    )
                  else
                    SurfaceCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: c.events
                            .map(
                              (HistoryEvent ev) => Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.xs),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Icon(Icons.circle,
                                        size: 8, color: scheme.secondary),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(ev.message,
                                              style: textTheme.bodyMedium),
                                          Text(
                                            _formatDateTime(ev.timestamp),
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                    color: scheme
                                                        .onSurfaceVariant),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
