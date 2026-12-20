import 'package:flutter/material.dart';

import '../data/response_guide_data.dart';
import '../theme/app_theme.dart';
import '../widgets/legal_disclaimer_banner.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';

/// Vertical timeline & step-by-step Data Breach Response Guide (7 steps).
class ResponseGuideScreen extends StatefulWidget {
  const ResponseGuideScreen({super.key});

  @override
  State<ResponseGuideScreen> createState() => _ResponseGuideScreenState();
}

class _ResponseGuideScreenState extends State<ResponseGuideScreen> {
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    const List<ResponseGuideStep> steps = ResponseGuideData.steps;
    final ResponseGuideStep current = steps[_activeIndex];

    return Scaffold(
      appBar: AppBar(title: const Text('Data Breach Response Guide')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: <Widget>[
              // Quick step selector bar
              SurfaceCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '7-STEP RESPONSE TIMELINE',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.secondary,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List<Widget>.generate(steps.length, (int i) {
                          final bool selected = i == _activeIndex;
                          return Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.sm),
                            child: ChoiceChip(
                              label: Text('Step ${i + 1}'),
                              selected: selected,
                              showCheckmark: false,
                              labelStyle: textTheme.labelMedium?.copyWith(
                                color: selected
                                    ? (scheme.brightness == Brightness.dark
                                        ? scheme.onPrimaryContainer
                                        : Colors.white)
                                    : scheme.onSurface,
                              ),
                              onSelected: (_) =>
                                  setState(() => _activeIndex = i),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Focused active step detail card
              SurfaceCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Text(
                            '${current.stepNumber}',
                            style: TextStyle(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'STEP ${current.stepNumber} OF ${steps.length}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: scheme.secondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                current.title,
                                style: textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(current.shortExplanation, style: textTheme.bodyLarge),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer.withAlpha(90),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'WHY THIS MATTERS',
                            style: textTheme.labelSmall?.copyWith(
                              color: scheme.secondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(current.whyImportant, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'SUGGESTED ACTIONS',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.secondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...current.suggestedActions.map(
                      (String action) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 17,
                              color: scheme.secondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(action, style: textTheme.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'PRACTICAL EXAMPLE',
                            style: textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            current.practicalExample,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (current.legalCaution != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      PillBadge(
                        label: 'Jurisdiction-specific rules may apply',
                        color: AppTheme.statusPartial(
                          Theme.of(context).brightness,
                        ),
                        icon: Icons.info_outline_rounded,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        current.legalCaution!,
                        style: textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _activeIndex > 0
                                ? () => setState(() => _activeIndex--)
                                : null,
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('Previous'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _activeIndex < steps.length - 1
                                ? () => setState(() => _activeIndex++)
                                : null,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Next Step'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
              Text(
                'All 7 Steps at a Glance',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),

              // Vertical timeline overview
              ...List<Widget>.generate(steps.length, (int i) {
                final ResponseGuideStep step = steps[i];
                final bool isSelected = i == _activeIndex;
                final bool isLast = i == steps.length - 1;
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(
                        width: 34,
                        child: Column(
                          children: <Widget>[
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? scheme.secondary
                                    : scheme.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${step.stepNumber}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.white
                                      : scheme.primary,
                                ),
                              ),
                            ),
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  color: scheme.outlineVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Padding(
                          padding:
                              EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
                          child: SurfaceCard(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            borderColor: isSelected ? scheme.secondary : null,
                            onTap: () => setState(() => _activeIndex = i),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(step.title, style: textTheme.titleSmall),
                                const SizedBox(height: 3),
                                Text(
                                  step.shortExplanation,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: AppSpacing.lg),
              const LegalDisclaimerBanner(),
            ],
          ),
        ),
      ),
    );
  }
}
