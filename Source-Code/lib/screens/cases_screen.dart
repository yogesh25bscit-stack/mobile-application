import 'package:flutter/material.dart';

import '../models/breach_case.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'case_detail_screen.dart';
import 'new_case_screen.dart';
import 'saved_checklists_screen.dart';

enum _CaseFilter { all, open, resolved }

/// My Cases tab: filter chips (All / Open / Resolved), case cards, and FAB.
class CasesScreen extends StatefulWidget {
  const CasesScreen({
    super.key,
    required this.controller,
    required this.onStartAssessment,
  });

  final AppController controller;
  final VoidCallback onStartAssessment;

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  _CaseFilter _filter = _CaseFilter.all;

  String _shortDate(DateTime dt) {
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
    return '$day ${months[dt.month - 1]} ${dt.year}';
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

  Future<void> _startNewCase() async {
    final BreachCase? created = await Navigator.of(context).push<BreachCase>(
      MaterialPageRoute<BreachCase>(
        builder: (_) => NewCaseScreen(controller: widget.controller),
      ),
    );
    if (created != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CaseDetailScreen(
            controller: widget.controller,
            caseId: created.id,
          ),
        ),
      );
    }
  }

  void _openSavedChecklists() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Saved Readiness Plans')),
          body: SavedChecklistsScreen(
            controller: widget.controller,
            onStartAssessment: widget.onStartAssessment,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Brightness b = Theme.of(context).brightness;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, _) {
        final List<BreachCase> allCases = widget.controller.cases;
        final List<BreachCase> filtered = allCases.where((BreachCase c) {
          switch (_filter) {
            case _CaseFilter.all:
              return true;
            case _CaseFilter.open:
              return c.status.isActive;
            case _CaseFilter.resolved:
              return !c.status.isActive;
          }
        }).toList();

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _startNewCase,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New case'),
          ),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    ChoiceChip(
                      label: Text('All (${allCases.length})'),
                      selected: _filter == _CaseFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = _CaseFilter.all),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    ChoiceChip(
                      label: Text('Open (${widget.controller.openCases.length})'),
                      selected: _filter == _CaseFilter.open,
                      onSelected: (_) =>
                          setState(() => _filter = _CaseFilter.open),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    ChoiceChip(
                      label: Text(
                          'Resolved (${widget.controller.resolvedCases.length})'),
                      selected: _filter == _CaseFilter.resolved,
                      onSelected: (_) =>
                          setState(() => _filter = _CaseFilter.resolved),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        children: <Widget>[
                          SurfaceCard(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Column(
                              children: <Widget>[
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 52,
                                  color: scheme.secondary,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  allCases.isEmpty
                                      ? "No cases yet. You're all clear."
                                      : 'No matching cases here.',
                                  style: textTheme.titleMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  allCases.isEmpty
                                      ? 'If you think something went wrong, start a guided case. Or take the 3-minute readiness check.'
                                      : 'Try switching the filter chips above.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                FilledButton.icon(
                                  onPressed: _startNewCase,
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('Start a New Case'),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                TextButton(
                                  onPressed: widget.onStartAssessment,
                                  child: const Text('Take 3-minute readiness check'),
                                ),
                              ],
                            ),
                          ),
                          if (widget.controller.savedChecklists.isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppSpacing.md),
                            OutlinedButton.icon(
                              onPressed: _openSavedChecklists,
                              icon: const Icon(Icons.bookmark_outline_rounded),
                              label: Text(
                                'View ${widget.controller.savedChecklists.length} Saved Readiness Plan(s)',
                              ),
                            ),
                          ],
                        ],
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          96,
                        ),
                        children: <Widget>[
                          ...filtered.map(
                            (BreachCase c) => Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: SurfaceCard(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CaseDetailScreen(
                                      controller: widget.controller,
                                      caseId: c.id,
                                    ),
                                  ),
                                ),
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            c.title,
                                            style: textTheme.titleMedium,
                                          ),
                                        ),
                                        PillBadge(
                                          label: c.status.label,
                                          color: _statusColor(c.status, b),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${c.incidentType.label} • Updated ${_shortDate(c.updatedAt)}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    LinearProgressIndicator(
                                      value: c.progress,
                                      minHeight: 6,
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.pill),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${c.completedActionsCount}/${c.actions.length} actions done',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (widget.controller.savedChecklists.isNotEmpty)
                            TextButton.icon(
                              onPressed: _openSavedChecklists,
                              icon: const Icon(Icons.bookmark_outline_rounded),
                              label: Text(
                                'Saved Readiness Plans (${widget.controller.savedChecklists.length})',
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
