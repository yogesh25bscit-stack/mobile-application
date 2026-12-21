import 'package:flutter/material.dart';

import '../data/glossary_data.dart';
import '../data/legal_content.dart';
import '../models/legal_concept.dart';
import '../theme/app_theme.dart';
import '../widgets/glossary_tooltip_text.dart';
import '../widgets/legal_disclaimer_banner.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';
import 'response_guide_screen.dart';

/// Searchable 7-category learning hub + link to the 7-step Response Guide.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  LegalCategory _selectedCategory = LegalCategory.understanding;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LegalConcept> _filteredEntries() {
    final String q = _query.trim().toLowerCase();
    final List<LegalConcept> base = q.isEmpty
        ? LegalContent.byCategory(_selectedCategory)
        : LegalContent.entries;
    if (q.isEmpty) return base;
    return base.where((LegalConcept entry) {
      return entry.title.toLowerCase().contains(q) ||
          entry.summary.toLowerCase().contains(q) ||
          entry.details.toLowerCase().contains(q) ||
          entry.example.toLowerCase().contains(q);
    }).toList();
  }

  IconData _iconForCategory(LegalCategory category) {
    switch (category) {
      case LegalCategory.understanding:
        return Icons.lightbulb_outline_rounded;
      case LegalCategory.types:
        return Icons.category_outlined;
      case LegalCategory.definitions:
        return Icons.menu_book_rounded;
      case LegalCategory.rights:
        return Icons.verified_user_outlined;
      case LegalCategory.responsibilities:
        return Icons.assignment_turned_in_outlined;
      case LegalCategory.practices:
        return Icons.lock_outline_rounded;
      case LegalCategory.action:
        return Icons.flash_on_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = scheme.brightness == Brightness.dark;
    final List<LegalConcept> entries = _filteredEntries();

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (String value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search breaches, rights, duties, practices...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
        ),
        if (_query.trim().isEmpty)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              children: LegalCategory.values.map((LegalCategory category) {
                final bool selected = _selectedCategory == category;
                final Color selectedLabelColor =
                    isDark ? scheme.onPrimaryContainer : Colors.white;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    avatar: Icon(
                      _iconForCategory(category),
                      size: 16,
                      color: selected
                          ? selectedLabelColor
                          : scheme.onSurfaceVariant,
                    ),
                    label: Text(category.label),
                    labelStyle: textTheme.labelMedium?.copyWith(
                      color: selected ? selectedLabelColor : scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    selected: selected,
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                  ),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        Expanded(
          child: entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.search_off_rounded,
                          size: 44,
                          color: scheme.outline,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No matching topics found.',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Try searching for "breach", "rights", "encryption", or "MFA".',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                      ],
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
                  itemCount: entries.length + 2,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (BuildContext context, int index) {
                    if (index == 0) {
                      return SurfaceCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        backgroundColor: scheme.secondaryContainer.withAlpha(90),
                        borderColor: scheme.secondary.withAlpha(80),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) =>
                                  const ResponseGuideScreen(),
                            ),
                          );
                        },
                        child: Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: scheme.secondary,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                              ),
                              child: const Icon(
                                Icons.alt_route_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    '7-Step Data Breach Response Guide',
                                    style: textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'View the interactive step-by-step timeline',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: scheme.secondary,
                            ),
                          ],
                        ),
                      );
                    }
                    if (index == entries.length + 1) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Glossary (tap any term)',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: GlossaryData.terms
                                .map((GlossaryTerm t) =>
                                    GlossaryTermChip(entry: t))
                                .toList(),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            'What to do if data is leaked',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          ...GlossaryData.leakedGuides.map(
                            (LeakedDataGuide guide) => Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: SurfaceCard(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: ExpansionTile(
                                  tilePadding: EdgeInsets.zero,
                                  title: Text(guide.title,
                                      style: textTheme.titleSmall),
                                  subtitle: Text(
                                    guide.summary,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  children: guide.steps
                                      .map(
                                        (String s) => ListTile(
                                          dense: true,
                                          contentPadding: EdgeInsets.zero,
                                          leading: Icon(
                                            Icons.check_circle_outline_rounded,
                                            size: 18,
                                            color: scheme.secondary,
                                          ),
                                          title: Text(s,
                                              style: textTheme.bodySmall),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'India-Specific Rules',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          ...GlossaryData.indiaSpecificItems.map(
                            (RegionBadgeItem item) => Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: SurfaceCard(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    PillBadge(
                                      label: item.regionLabel,
                                      color: AppTheme.statusPartial(
                                        Theme.of(context).brightness,
                                      ),
                                      icon: Icons.public_rounded,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(item.title,
                                        style: textTheme.titleSmall),
                                    const SizedBox(height: 4),
                                    Text(item.summary,
                                        style: textTheme.bodyMedium),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.keyPoint,
                                      style: textTheme.bodySmall?.copyWith(
                                        fontStyle: FontStyle.italic,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const LegalDisclaimerBanner(),
                        ],
                      );
                    }
                    final LegalConcept entry = entries[index - 1];
                    return _ConceptCard(
                      entry: entry,
                      showCategoryTag: _query.trim().isNotEmpty,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ConceptCard extends StatefulWidget {
  const _ConceptCard({
    required this.entry,
    required this.showCategoryTag,
  });

  final LegalConcept entry;
  final bool showCategoryTag;

  @override
  State<_ConceptCard> createState() => _ConceptCardState();
}

class _ConceptCardState extends State<_ConceptCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final LegalConcept e = widget.entry;

    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: () => setState(() => _expanded = !_expanded),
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
                    if (widget.showCategoryTag ||
                        e.jurisdictionNote != null) ...<Widget>[
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          if (widget.showCategoryTag)
                            PillBadge(
                              label: e.category.singularLabel,
                              color: scheme.secondary,
                            ),
                          if (e.jurisdictionNote != null)
                            PillBadge(
                              label: 'Jurisdiction-specific',
                              color: AppTheme.statusPartial(
                                Theme.of(context).brightness,
                              ),
                              icon: Icons.public_rounded,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(e.title, style: textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer.withAlpha(110),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        'In simple words: ${e.summary}',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                _expanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          if (_expanded) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
            Text(e.details, style: textTheme.bodyMedium),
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
                      color: scheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(e.example, style: textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.shield_outlined, size: 17, color: scheme.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Why it matters: ${e.whyItMatters}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
            if (e.jurisdictionNote != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Note: ${e.jurisdictionNote!}',
                style: textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
