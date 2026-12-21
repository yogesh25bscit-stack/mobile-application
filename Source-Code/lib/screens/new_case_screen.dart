import 'package:flutter/material.dart';

import '../data/case_action_generator.dart';
import '../models/breach_case.dart';
import '../models/checklist_item.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';

/// Guided 3-step wizard to create a new [BreachCase]:
/// Step A: What happened?
/// Step B: What data may be exposed? (with "I don't know" helper)
/// Step C: Review personalized action plan and save.
class NewCaseScreen extends StatefulWidget {
  const NewCaseScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<NewCaseScreen> createState() => _NewCaseScreenState();
}

class _NewCaseScreenState extends State<NewCaseScreen> {
  int _step = 0; // 0 = What happened, 1 = Exposed data, 2 = Action plan
  IncidentType _incidentType = IncidentType.notSure;
  final Set<ExposedDataType> _selectedData = <ExposedDataType>{};
  final TextEditingController _titleController = TextEditingController();
  List<CaseAction> _generatedActions = <CaseAction>[];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  bool get _isDataUnknown =>
      _selectedData.contains(ExposedDataType.unknown) || _selectedData.isEmpty;

  void _toggleData(ExposedDataType type) {
    setState(() {
      if (type == ExposedDataType.unknown) {
        _selectedData
          ..clear()
          ..add(ExposedDataType.unknown);
      } else {
        _selectedData.remove(ExposedDataType.unknown);
        if (_selectedData.contains(type)) {
          _selectedData.remove(type);
        } else {
          _selectedData.add(type);
        }
      }
    });
  }

  void _goNext() {
    if (_step == 0) {
      setState(() => _step = 1);
    } else if (_step == 1) {
      final List<ExposedDataType> chosen = _selectedData.isEmpty
          ? <ExposedDataType>[ExposedDataType.unknown]
          : _selectedData.toList();
      _generatedActions = CaseActionGenerator.generate(
        incidentType: _incidentType,
        exposedData: chosen,
        dataUnknown: _isDataUnknown,
      );
      if (_titleController.text.trim().isEmpty) {
        _titleController.text = _incidentType.label;
      }
      setState(() => _step = 2);
    }
  }

  void _goBack() {
    if (_step > 0) {
      setState(() => _step -= 1);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _createCase() async {
    final DateTime now = DateTime.now();
    final List<ExposedDataType> chosen = _selectedData.isEmpty
        ? <ExposedDataType>[ExposedDataType.unknown]
        : _selectedData.toList();

    final BreachCase newCase = BreachCase(
      id: 'case_${now.microsecondsSinceEpoch}',
      title: _titleController.text.trim().isEmpty
          ? _incidentType.label
          : _titleController.text.trim(),
      incidentType: _incidentType,
      exposedData: chosen,
      dataUnknown: _isDataUnknown,
      status: CaseStatus.open,
      actions: _generatedActions,
      createdAt: now,
      updatedAt: now,
    );

    final BreachCase saved = await widget.controller.addCase(newCase);
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  void _showExplanationSheet(CaseAction action) {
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
              Text('In simple words', style: textTheme.labelSmall?.copyWith(
                color: scheme.secondary,
                letterSpacing: 1.0,
              )),
              const SizedBox(height: 6),
              Text(action.title, style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              Text(action.explanation, style: textTheme.bodyLarge),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Why this priority (${action.priority.label}): ${action.priorityReason}',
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

  IconData _iconForIncident(IncidentType type) {
    switch (type) {
      case IncidentType.lostDevice:
        return Icons.phone_android_rounded;
      case IncidentType.phishing:
        return Icons.phishing_rounded;
      case IncidentType.passwordLeaked:
        return Icons.password_rounded;
      case IncidentType.accountHacked:
        return Icons.manage_accounts_rounded;
      case IncidentType.malware:
        return Icons.bug_report_rounded;
      case IncidentType.wrongRecipient:
        return Icons.forward_to_inbox_rounded;
      case IncidentType.notSure:
        return Icons.help_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Breach Case'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: _goBack,
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: <Widget>[
              // Step progress indicator
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Step ${_step + 1} of 3 • ${_step == 0 ? 'What happened?' : _step == 1 ? 'What data was exposed?' : 'Your action plan'}',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: (_step + 1) / 3,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      minHeight: 6,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: <Widget>[
                    if (_step == 0) _buildStepA(context),
                    if (_step == 1) _buildStepB(context),
                    if (_step == 2) _buildStepC(context),
                  ],
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Row(
                    children: <Widget>[
                      if (_step > 0) ...<Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _goBack,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                            ),
                            child: const Text('Back'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: _step < 2 ? _goNext : _createCase,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                          ),
                          icon: Icon(
                            _step < 2
                                ? Icons.arrow_forward_rounded
                                : Icons.check_rounded,
                          ),
                          label: Text(
                            _step < 2 ? 'Continue' : 'Save & Start Case',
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
      ),
    );
  }

  Widget _buildStepA(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('What happened?', style: textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          'Pick the option that sounds closest. You can change details later.',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        ...IncidentType.values.map((IncidentType type) {
          final bool selected = _incidentType == type;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Semantics(
              button: true,
              selected: selected,
              label: '${type.label}. ${type.shortSummary}',
              child: SurfaceCard(
                onTap: () => setState(() => _incidentType = type),
                borderColor: selected ? scheme.secondary : null,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    CircleAvatar(
                      backgroundColor: selected
                          ? scheme.secondaryContainer
                          : scheme.surfaceContainerHighest,
                      child: Icon(
                        _iconForIncident(type),
                        color: selected
                            ? scheme.secondary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(type.label, style: textTheme.titleSmall),
                          const SizedBox(height: 2),
                          Text(
                            type.shortSummary,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected
                          ? scheme.secondary
                          : scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Color _riskColor(ActionPriority priority, Brightness b) {
    switch (priority) {
      case ActionPriority.high:
        return AppTheme.priorityHigh(b);
      case ActionPriority.medium:
        return AppTheme.priorityMedium(b);
      case ActionPriority.low:
        return AppTheme.priorityLow(b);
    }
  }

  Widget _buildStepB(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness b = Theme.of(context).brightness;
    final bool showUnknownHelper =
        _selectedData.contains(ExposedDataType.unknown);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('What data may be exposed?', style: textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          'Select everything that applies, or tap "I don\'t know" and we will guide you.',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        ...ExposedDataType.values.map((ExposedDataType type) {
          final bool selected = _selectedData.contains(type);
          final Color riskColor = _riskColor(type.riskLevel, b);
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: SurfaceCard(
              onTap: () => _toggleData(type),
              borderColor: selected ? scheme.secondary : null,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Checkbox(
                    value: selected,
                    onChanged: (_) => _toggleData(type),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                type.label,
                                style: textTheme.titleSmall,
                              ),
                            ),
                            if (type != ExposedDataType.unknown)
                              PillBadge(
                                label: type.riskLabel,
                                color: riskColor,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          type.plainExplanation,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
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
        if (showUnknownHelper) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          SurfaceCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            borderColor: scheme.secondary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.lightbulb_rounded, color: scheme.secondary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        "How to find out what was exposed",
                        style: textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ...CaseActionGenerator.unknownDataChecks.map(
                  (check) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('• ${check.title}',
                            style: textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            check.tip,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  'You can continue now. We will mark this case as "unknown data" so you can update it later.',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStepC(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Your personalized action plan', style: textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          'Based on the 7 data breach response steps, sorted so the most urgent actions come first.',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Case title',
            hintText: 'e.g., Lost phone near bus stop',
            prefixIcon: Icon(Icons.label_outline_rounded),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (_isDataUnknown)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: SurfaceCard(
              borderColor: AppTheme.softAmber,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.info_outline_rounded,
                      color: AppTheme.softAmber),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Exposed data is marked "Unknown" for now. You can update it anytime in the case tracker.',
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ..._generatedActions.map((CaseAction action) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: SurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      PillBadge.priority(context, action.priority),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        CaseActionGenerator.stepLabel(action.stepKey),
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(action.title, style: textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    'Why this matters: ${action.why}',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => _showExplanationSheet(action),
                      icon: const Icon(Icons.help_outline_rounded, size: 18),
                      label: const Text("I don't understand this"),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, 36),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
