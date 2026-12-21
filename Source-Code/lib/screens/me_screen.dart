import 'package:flutter/material.dart';

import '../models/breach_case.dart';
import '../models/user_profile.dart';
import '../services/pdf_report_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/score_trend_chart.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';

/// Me tab: editable profile card, streak & badges, readiness score trend
/// (when 2+ assessments exist), unified history timeline, and settings.
class MeScreen extends StatelessWidget {
  const MeScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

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
    final String day = dt.day.toString().padLeft(2, '0');
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    return '$day ${months[dt.month - 1]} ${dt.year}, $hh:$mm';
  }

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final UserProfile current = controller.profile;
    final TextEditingController nameCtrl =
        TextEditingController(text: current.name);
    UserType type = current.userType;
    String region = current.region;
    AppLanguage lang = current.language;

    final bool? save = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setLocal) => AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Name (optional)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<UserType>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'User type'),
                  items: UserType.values
                      .map(
                        (UserType t) => DropdownMenuItem<UserType>(
                          value: t,
                          child: Text(t.label),
                        ),
                      )
                      .toList(),
                  onChanged: (UserType? v) {
                    if (v != null) setLocal(() => type = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: UserProfile.regionOptions.contains(region)
                      ? region
                      : 'Other',
                  decoration: const InputDecoration(labelText: 'Region'),
                  items: UserProfile.regionOptions
                      .map(
                        (String r) => DropdownMenuItem<String>(
                          value: r,
                          child: Text(r),
                        ),
                      )
                      .toList(),
                  onChanged: (String? v) {
                    if (v != null) setLocal(() => region = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<AppLanguage>(
                  initialValue: lang,
                  decoration: const InputDecoration(labelText: 'Language'),
                  items: AppLanguage.values
                      .map(
                        (AppLanguage l) => DropdownMenuItem<AppLanguage>(
                          value: l,
                          enabled: l.isAvailable,
                          child: Text(l.label),
                        ),
                      )
                      .toList(),
                  onChanged: (AppLanguage? v) {
                    if (v != null && v.isAvailable) {
                      setLocal(() => lang = v);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (save == true) {
      await controller.updateProfile(
        current.copyWith(
          name: nameCtrl.text.trim(),
          userType: type,
          region: region,
          language: lang,
        ),
      );
    }
    nameCtrl.dispose();
  }

  Future<void> _confirmClearData(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Clear all local data?'),
        content: const Text(
          'This removes all cases, notes, saved assessments, and history stored on this device. This cannot be undone.',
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
            child: const Text('Clear Data'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.clearAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local data cleared.')),
        );
      }
    }
  }

  IconData _eventIcon(HistoryEventType type) {
    switch (type) {
      case HistoryEventType.caseCreated:
        return Icons.add_circle_outline_rounded;
      case HistoryEventType.stepCompleted:
        return Icons.check_circle_outline_rounded;
      case HistoryEventType.noteAdded:
        return Icons.note_add_outlined;
      case HistoryEventType.evidenceAdded:
        return Icons.description_outlined;
      case HistoryEventType.statusChanged:
        return Icons.sync_rounded;
      case HistoryEventType.dataUpdated:
        return Icons.edit_note_rounded;
      case HistoryEventType.caseResolved:
        return Icons.task_alt_rounded;
      case HistoryEventType.assessmentCompleted:
        return Icons.verified_user_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final UserProfile p = controller.profile;
        final TextTheme textTheme = Theme.of(context).textTheme;
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final Brightness b = Theme.of(context).brightness;
        final trend = controller.readinessTrend;
        final List<HistoryEvent> events = controller.history;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: <Widget>[
            // Profile Card
            SurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(Icons.person_rounded,
                        color: scheme.primary, size: 28),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(p.displayName, style: textTheme.titleMedium),
                        Text(
                          '${p.userType.label} • ${p.region} • ${p.language.label}',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showEditProfileDialog(context),
                    child: const Text('Edit'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Streaks & Badges
            SurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Progress & Badges', style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      PillBadge(
                        label: '${controller.streakDays} day(s) of learning',
                        color: scheme.secondary,
                        icon: Icons.local_fire_department_rounded,
                      ),
                      PillBadge(
                        label: controller.hasPreparedBadge
                            ? 'Prepared badge earned (80%+)'
                            : 'Prepared badge: reach 80%+',
                        color: controller.hasPreparedBadge
                            ? AppTheme.statusComplete(b)
                            : scheme.onSurfaceVariant,
                        icon: Icons.verified_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Score Trend Chart (shown when 2+ assessments exist)
            if (trend.length >= 2) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              Text('Readiness Score Trend', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              SurfaceCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Latest: ${trend.last.percent}% (${trend.length} checks)',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ScoreTrendChart(
                      scores: trend.map((e) => e.percent).toList(),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Unified History Timeline
            Text('History', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            if (events.isEmpty)
              SurfaceCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'No activity yet. Start a case or complete a readiness check to build your timeline.',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              SurfaceCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: events.take(25).map((HistoryEvent ev) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(_eventIcon(ev.type),
                              size: 18, color: scheme.secondary),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(ev.message, style: textTheme.bodyMedium),
                                Text(
                                  _formatDate(ev.timestamp),
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

            const SizedBox(height: AppSpacing.lg),

            // Settings
            Text('Settings', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            SurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.brightness_6_rounded),
                    title: const Text('Theme'),
                    subtitle: Text('Current: ${controller.themeMode.name}'),
                    trailing: TextButton(
                      onPressed: controller.cycleThemeMode,
                      child: const Text('Switch'),
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text('Text size'),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          children: AppTextScale.values.map((AppTextScale s) {
                            return ChoiceChip(
                              label: Text(s.label),
                              selected: controller.textScale == s,
                              onSelected: (_) => controller.setTextScale(s),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reminders'),
                    subtitle: const Text(
                      'Optional reminders for pending case actions and 30-day checkups.',
                    ),
                    value: controller.remindersEnabled,
                    onChanged: controller.setRemindersEnabled,
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.picture_as_pdf_outlined),
                    title: const Text('Export all data as PDF'),
                    subtitle: const Text('Cases, assessments, and history.'),
                    onTap: () => PdfReportService.shareAllDataReport(controller),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.delete_outline_rounded,
                        color: scheme.error),
                    title: Text(
                      'Clear all local data',
                      style: TextStyle(color: scheme.error),
                    ),
                    onTap: () => _confirmClearData(context),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
