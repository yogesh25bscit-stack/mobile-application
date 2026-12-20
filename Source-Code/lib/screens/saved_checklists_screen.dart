import 'package:flutter/material.dart';

import '../models/saved_checklist.dart';
import '../services/pdf_report_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'saved_detail_screen.dart';

/// Lists saved assessments & prioritized follow-up checklists.
class SavedChecklistsScreen extends StatelessWidget {
  const SavedChecklistsScreen({
    super.key,
    required this.controller,
    required this.onStartAssessment,
  });

  final AppController controller;
  final VoidCallback onStartAssessment;

  String _formatDate(DateTime dt) {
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
    final String month = months[dt.month - 1];
    final String day = dt.day.toString().padLeft(2, '0');
    final String hour = dt.hour.toString().padLeft(2, '0');
    final String min = dt.minute.toString().padLeft(2, '0');
    return '$day $month ${dt.year}, $hour:$min';
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SavedChecklist list,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Saved Assessment?'),
          content: Text(
            'Remove "${list.title}" and its follow-up tracking progress?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await controller.deleteSavedChecklist(list.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted "${list.title}".')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<SavedChecklist> lists = controller.savedChecklists;

    if (lists.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: SurfaceCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.bookmark_border_rounded,
                    size: 36,
                    color: scheme.secondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'No Saved Follow-Up Plans Yet',
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Complete the breach response checklist assessment, review '
                  'your missing actions, and save a prioritized follow-up plan '
                  'to track offline.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: onStartAssessment,
                  icon: const Icon(Icons.checklist_rounded),
                  label: const Text('Start Assessment'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      itemCount: lists.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: AppSpacing.md),
      itemBuilder: (BuildContext context, int index) {
        final SavedChecklist list = lists[index];
        final int followUpPct = (list.completionProgress * 100).round();
        final bool allDone = list.pendingCount == 0;
        final Color progressColor =
            allDone ? AppTheme.statusComplete(b) : scheme.secondary;

        return SurfaceCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(list.title, style: textTheme.titleMedium),
                        const SizedBox(height: 3),
                        Text(
                          'Saved ${_formatDate(list.updatedAt)}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    tooltip: 'Download PDF',
                    onPressed: () => PdfReportService.downloadOrShareSaved(list),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    tooltip: 'Delete saved assessment',
                    onPressed: () => _confirmDelete(context, list),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: list.completionProgress,
                  minHeight: 7,
                  color: progressColor,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  PillBadge(
                    label: list.currentStatus,
                    color: progressColor,
                    icon: allDone
                        ? Icons.check_circle_outline_rounded
                        : Icons.timelapse_rounded,
                  ),
                  PillBadge.neutral(
                    context,
                    '${list.pendingCount} pending • $followUpPct% follow-up',
                  ),
                  PillBadge.neutral(
                    context,
                    'Assessment: ${list.completionPercent}%',
                  ),
                ],
              ),
              if (list.answersSnapshot.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () async {
                      await controller
                          .loadAnswersIntoCurrent(list.answersSnapshot);
                      onStartAssessment();
                    },
                    icon: const Icon(Icons.replay_rounded, size: 17),
                    label: const Text('Resume / Edit in Assessment'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
