import 'package:flutter/material.dart';

import '../data/glossary_data.dart';
import '../theme/app_theme.dart';

/// Tappable chip that opens a simple bottom-sheet meaning for a glossary term.
class GlossaryTermChip extends StatelessWidget {
  const GlossaryTermChip({
    super.key,
    required this.entry,
  });

  final GlossaryTerm entry;

  void _showMeaning(BuildContext context) {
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
                'GLOSSARY • IN SIMPLE WORDS',
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.secondary,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 6),
              Text(entry.term, style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(entry.shortMeaning, style: textTheme.bodyLarge),
              if (entry.example != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Example: ${entry.example}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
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

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(entry.term),
      avatar: const Icon(Icons.help_outline_rounded, size: 16),
      onPressed: () => _showMeaning(context),
    );
  }
}
