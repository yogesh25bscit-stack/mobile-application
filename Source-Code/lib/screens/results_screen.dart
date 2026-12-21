import 'package:flutter/material.dart';

import '../models/breach_case.dart';
import '../models/checklist_item.dart';
import '../models/saved_checklist.dart';
import '../services/pdf_report_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/legal_disclaimer_banner.dart';
import '../widgets/phase_progress_list.dart';
import '../widgets/readiness_gauge.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'case_detail_screen.dart';
import 'saved_detail_screen.dart';

/// Assessment Results Dashboard with scores, missing actions, and PDF export.
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.controller,
    required this.onOpenSavedTab,
  });

  final AppController controller;
  final VoidCallback onOpenSavedTab;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _missingSectionKey = GlobalKey();
  bool _exportingPdf = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToMissingActions() {
    final BuildContext? ctx = _missingSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _downloadPdf() async {
    setState(() => _exportingPdf = true);
    try {
      await PdfReportService.downloadOrShareController(widget.controller);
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

  Future<void> _showSaveDialog() async {
    final DateTime now = DateTime.now();
    final String defaultName =
        'Breach Assessment (${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')})';
    final TextEditingController nameController =
        TextEditingController(text: defaultName);

    final bool? shouldSave = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Save Assessment & Follow-Up Plan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Saves your assessment snapshot and ${widget.controller.missingActions.length} '
                'prioritized missing action(s) (High → Medium → Low) for offline tracking.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Assessment name',
                ),
              ),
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
              label: const Text('Save Assessment'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true || !mounted) return;

    final SavedChecklist saved =
        await widget.controller.savePrioritizedChecklist(
      title: nameController.text,
      isSubmittedAssessment: true,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved "${saved.title}" (${saved.items.length} follow-up actions).',
        ),
      ),
    );
    widget.onOpenSavedTab();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => SavedDetailScreen(
          controller: widget.controller,
          checklistId: saved.id,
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment Results'),
        actions: <Widget>[
          IconButton(
            onPressed: _exportingPdf ? null : _downloadPdf,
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
          child: ListenableBuilder(
            listenable: c,
            builder: (BuildContext context, _) {
              final List<ChecklistItem> missing = c.missingActions;

              return ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  // Educational disclaimer at top of results
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    backgroundColor: scheme.secondaryContainer.withAlpha(85),
                    borderColor: scheme.secondary.withAlpha(70),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: scheme.secondary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Educational Assessment: Completion % reflects your '
                            'self-assessed readiness across applicable items — '
                            'not a formal legal compliance score.',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Circular score + Summary cards
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: <Widget>[
                        ReadinessGauge(
                          score: c.readinessScore,
                          label: c.readinessLabel,
                          size: 124,
                          strokeWidth: 11,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(c.readinessLabel, style: textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          missing.isEmpty
                              ? 'No actions marked Not Completed.'
                              : '${missing.length} incomplete action(s) prioritized for follow-up.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _CountTile(
                                label: 'Completed',
                                count: c.completedCount,
                                color: AppTheme.statusComplete(b),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _CountTile(
                                label: 'Incomplete',
                                count: c.notCompletedCount,
                                color: AppTheme.statusMissing(b),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _CountTile(
                                label: 'N/A',
                                count: c.notApplicableCount,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          alignment: WrapAlignment.center,
                          children: <Widget>[
                            OutlinedButton.icon(
                              onPressed: _scrollToMissingActions,
                              icon: const Icon(Icons.list_alt_rounded),
                              label: const Text('View Missing Actions'),
                            ),
                            FilledButton.icon(
                              onPressed: _showSaveDialog,
                              icon: const Icon(Icons.bookmark_add_rounded),
                              label: const Text('Save Assessment'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _exportingPdf ? null : _downloadPdf,
                              icon: const Icon(Icons.download_rounded),
                              label: Text(
                                _exportingPdf
                                    ? 'Preparing PDF...'
                                    : 'Download PDF',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // What does X% mean?
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'What does ${c.readinessPercent}% mean?',
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          c.readinessPercent >= 76
                              ? 'You are well prepared. Keep practicing good habits and re-check every 30 days.'
                              : c.readinessPercent >= 41
                                  ? 'You are partly ready. Fixing the top High-priority gaps will make you much safer.'
                                  : 'High risk right now. Start with 1 or 2 High-priority actions below.',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            PillBadge(
                              label: '0–40% High risk',
                              color: AppTheme.priorityHigh(b),
                            ),
                            PillBadge(
                              label: '41–75% Partly ready',
                              color: AppTheme.priorityMedium(b),
                            ),
                            PillBadge(
                              label: '76–100% Well prepared',
                              color: AppTheme.statusComplete(b),
                            ),
                          ],
                        ),
                        if (missing.isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () async {
                                final BreachCase created = await c
                                    .createCaseFromMissingActions();
                                if (!context.mounted) return;
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CaseDetailScreen(
                                      controller: c,
                                      caseId: created.id,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.create_new_folder_rounded),
                              label: const Text(
                                'Create a follow-up case from missing actions',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),
                  const SectionHeader(
                    title: 'Category-Wise Completion',
                    subtitle: 'Not Applicable items are excluded from category totals',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PhaseProgressList(controller: c),

                  const SizedBox(height: AppSpacing.xl),
                  Container(
                    key: _missingSectionKey,
                    child: SectionHeader(
                      title: 'Missing Actions & Priorities (${missing.length})',
                      subtitle:
                          'Informational priority based on exposure impact (not legal advice)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  if (missing.isEmpty)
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
                              'No actions were marked Not Completed. Save this '
                              'assessment or download the PDF report for your records.',
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...missing.map((ChecklistItem item) {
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
                                  PillBadge.neutral(context, item.phase.label),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(item.title, style: textTheme.titleMedium),
                              const SizedBox(height: 6),
                              Text(
                                'Why ${item.priority.label}: ${item.priorityReason}',
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHighest,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                child: Text(
                                  'Next step: ${item.suggestedNextStep}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () {
                                    c.setStatus(
                                      item.id,
                                      AssessmentStatus.completed,
                                    );
                                  },
                                  icon: Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 18,
                                    color: AppTheme.statusComplete(b),
                                  ),
                                  label: Text(
                                    'Mark Completed',
                                    style: TextStyle(
                                      color: AppTheme.statusComplete(b),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: AppSpacing.lg),
                  const LegalDisclaimerBanner(),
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
