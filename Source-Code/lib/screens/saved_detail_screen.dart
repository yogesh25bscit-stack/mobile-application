import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../services/pdf_report_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';

enum _FollowUpFilter { all, pending, done }

/// Detailed tracker for one saved assessment & prioritized follow-up checklist.
class SavedDetailScreen extends StatefulWidget {
  const SavedDetailScreen({
    super.key,
    required this.controller,
    required this.checklistId,
  });

  final AppController controller;
  final String checklistId;

  @override
  State<SavedDetailScreen> createState() => _SavedDetailScreenState();
}

class _SavedDetailScreenState extends State<SavedDetailScreen> {
  _FollowUpFilter _filter = _FollowUpFilter.all;
  bool _exportingPdf = false;

  Future<void> _downloadPdf(SavedChecklist list) async {
    setState(() => _exportingPdf = true);
    try {
      await PdfReportService.downloadOrShareSaved(list);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not generate PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exportingPdf = false);
    }
  }

  Future<void> _editNote(SavedFollowUpItem item) async {
    final TextEditingController noteController =
        TextEditingController(text: item.note);
    final bool? save = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Follow-Up Note'),
          content: TextField(
            controller: noteController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: item.title,
              hintText:
                  'Add owner, ticket link, date completed, or reminders...',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save Note'),
            ),
          ],
        );
      },
    );
    if (save == true) {
      await widget.controller.updateFollowUpNote(
        widget.checklistId,
        item.itemId,
        noteController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = b == Brightness.dark;
    final Color selectedLabelColor =
        isDark ? scheme.onPrimaryContainer : Colors.white;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, _) {
        final SavedChecklist? list =
            widget.controller.findSavedById(widget.checklistId);
        if (list == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Saved Checklist')),
            body: const Center(
              child: Text('This saved checklist was deleted.'),
            ),
          );
        }

        final List<SavedFollowUpItem> filtered = list.items.where(
          (SavedFollowUpItem item) {
            switch (_filter) {
              case _FollowUpFilter.all:
                return true;
              case _FollowUpFilter.pending:
                return !item.isDone;
              case _FollowUpFilter.done:
                return item.isDone;
            }
          },
        ).toList();

        final int pct = (list.completionProgress * 100).round();
        final Color progressColor =
            pct == 100 ? AppTheme.statusComplete(b) : scheme.secondary;

        return Scaffold(
          appBar: AppBar(
            title: Text(list.title),
            actions: <Widget>[
              IconButton(
                onPressed: _exportingPdf ? null : () => _downloadPdf(list),
                tooltip: 'Download PDF Report',
                icon: _exportingPdf
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.picture_as_pdf_outlined),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.sm,
                    ),
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                '${list.completedCount} of ${list.items.length} follow-up actions completed',
                                style: textTheme.titleSmall,
                              ),
                              Text(
                                '$pct%',
                                style: textTheme.titleSmall?.copyWith(
                                  color: progressColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: LinearProgressIndicator(
                              value: list.completionProgress,
                              minHeight: 8,
                              color: progressColor,
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: <Widget>[
                              ChoiceChip(
                                label: Text('All (${list.items.length})'),
                                labelStyle: textTheme.labelMedium?.copyWith(
                                  color: _filter == _FollowUpFilter.all
                                      ? selectedLabelColor
                                      : scheme.onSurface,
                                ),
                                selected: _filter == _FollowUpFilter.all,
                                showCheckmark: false,
                                onSelected: (_) => setState(
                                    () => _filter = _FollowUpFilter.all),
                              ),
                              ChoiceChip(
                                label: Text('Pending (${list.pendingCount})'),
                                labelStyle: textTheme.labelMedium?.copyWith(
                                  color: _filter == _FollowUpFilter.pending
                                      ? selectedLabelColor
                                      : scheme.onSurface,
                                ),
                                selected: _filter == _FollowUpFilter.pending,
                                showCheckmark: false,
                                onSelected: (_) => setState(
                                    () => _filter = _FollowUpFilter.pending),
                              ),
                              ChoiceChip(
                                label: Text('Done (${list.completedCount})'),
                                labelStyle: textTheme.labelMedium?.copyWith(
                                  color: _filter == _FollowUpFilter.done
                                      ? selectedLabelColor
                                      : scheme.onSurface,
                                ),
                                selected: _filter == _FollowUpFilter.done,
                                showCheckmark: false,
                                onSelected: (_) => setState(
                                    () => _filter = _FollowUpFilter.done),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(
                              _filter == _FollowUpFilter.pending
                                  ? 'Every follow-up action is marked done!'
                                  : 'No actions match this filter yet.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.xs,
                              AppSpacing.lg,
                              AppSpacing.xxl,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    const SizedBox(height: AppSpacing.md),
                            itemBuilder: (BuildContext context, int index) {
                              final SavedFollowUpItem item = filtered[index];
                              return _FollowUpItemCard(
                                item: item,
                                onToggleDone: () => widget.controller
                                    .toggleFollowUpItem(list.id, item.itemId),
                                onEditNote: () => _editNote(item),
                              );
                            },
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

class _FollowUpItemCard extends StatefulWidget {
  const _FollowUpItemCard({
    required this.item,
    required this.onToggleDone,
    required this.onEditNote,
  });

  final SavedFollowUpItem item;
  final VoidCallback onToggleDone;
  final VoidCallback onEditNote;

  @override
  State<_FollowUpItemCard> createState() => _FollowUpItemCardState();
}

class _FollowUpItemCardState extends State<_FollowUpItemCard> {
  bool _showSteps = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final SavedFollowUpItem item = widget.item;

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(8, 14, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Checkbox(
            value: item.isDone,
            onChanged: (_) => widget.onToggleDone(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    item.isDone
                        ? PillBadge(
                            label: 'Completed',
                            color: AppTheme.statusComplete(b),
                            icon: Icons.check_circle_outline_rounded,
                          )
                        : PillBadge.priority(context, item.priority),
                    PillBadge.neutral(context, item.phase.label),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  style: textTheme.titleMedium?.copyWith(
                    decoration: item.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: item.isDone
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.priorityReason,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Next step: ${item.suggestedNextStep}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (item.note.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer.withAlpha(85),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(item.note, style: textTheme.bodySmall),
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: <Widget>[
                    TextButton.icon(
                      onPressed: widget.onEditNote,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: const Size(0, 30),
                      ),
                      icon: const Icon(Icons.edit_note_rounded, size: 17),
                      label: Text(
                        item.note.isEmpty ? 'Add note' : 'Edit note',
                        style: const TextStyle(fontSize: 12.6),
                      ),
                    ),
                    if (item.actionSteps.isNotEmpty)
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _showSteps = !_showSteps),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          minimumSize: const Size(0, 30),
                        ),
                        icon: Icon(
                          _showSteps
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 17,
                        ),
                        label: Text(
                          _showSteps ? 'Hide steps' : 'Action steps',
                          style: const TextStyle(fontSize: 12.6),
                        ),
                      ),
                  ],
                ),
                if (_showSteps) ...<Widget>[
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
