import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/surface_card.dart';

/// Me tab (Phase 1 baseline wired to profile & theme; full history timeline,
/// score trend chart, export-all PDF, and reminders added in Phase 4).
class MeScreen extends StatelessWidget {
  const MeScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final UserProfile p = controller.profile;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        SurfaceCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 26,
                backgroundColor: scheme.primaryContainer,
                child: Icon(Icons.person_rounded, color: scheme.primary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(p.displayName, style: textTheme.titleMedium),
                    Text(
                      '${p.userType.label} • ${p.region}',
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
        const SizedBox(height: AppSpacing.md),
        SurfaceCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Theme', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.tonalIcon(
                onPressed: controller.cycleThemeMode,
                icon: const Icon(Icons.brightness_6_rounded),
                label: Text('Current: ${controller.themeMode.name}'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
