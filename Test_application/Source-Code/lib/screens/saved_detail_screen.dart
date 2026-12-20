import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';

enum _FollowUpFilter { all, pending, done }

/// Detailed tracker for one saved prioritized follow-up checklist.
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
              hintText: 'Add owner, ticket link, date completed, or reminders...',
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

        return Scaffold(
          appBar: AppBar(title: Text(list.title)),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: SurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            '${list.completedCount} of ${list.items.length} actions completed',
                            style: const TextStyle(
                              fontSize: 13.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '$pct%',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: pct == 100
                                  ? AppTheme.statusComplete(b)
                                  : scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: list.completionProgress,
                          minHeight: 8,
                          color: pct == 100
                              ? AppTheme.statusComplete(b)
                              : scheme.primary,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: <Widget>[
                          ChoiceChip(
                            label: Text('All (${list.items.length})'),
                            selected: _filter == _FollowUpFilter.all,
                            onSelected: (_) =>
                                setState(() => _filter = _FollowUpFilter.all),
                          ),
                          ChoiceChip(
                            label: Text('Pending (${list.pendingCount})'),
                            selected: _filter == _FollowUpFilter.pending,
                            onSelected: (_) => setState(
                                () => _filter = _FollowUpFilter.pending),
                          ),
                          ChoiceChip(
                            label: Text('Done (${list.completedCount})'),
                            selected: _filter == _FollowUpFilter.done,
                            onSelected: (_) =>
                                setState(() => _filter = _FollowUpFilter.done),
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
                          style: TextStyle(
                            fontSize: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: filtered.length,
                        separatorBuilder:
                            (BuildContext context, int index) =>
                                const SizedBox(height: 10),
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
    final SavedFollowUpItem item = widget.item;

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 14, 12),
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
                    PillBadge.priority(context, item.priority),
                    PillBadge.status(context, item.originalStatus),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    decoration: item.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: item.isDone
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.phase.label} • Target: ${item.dueWindow}',
                  style: TextStyle(
                    fontSize: 12.2,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (item.note.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withAlpha(85),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.note,
                      style: TextStyle(
                        fontSize: 12.6,
                        color: scheme.onSurface,
                      ),
                    ),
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
                        style: const TextStyle(fontSize: 12.5),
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
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                  ],
                ),
                if (_showSteps) ...<Widget>[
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
                                fontSize: 12.5,
                                color: scheme.onSurface,
                              ),
                            ),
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
