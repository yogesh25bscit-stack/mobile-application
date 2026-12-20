import 'package:flutter/material.dart';

import '../data/legal_content.dart';
import '../models/legal_concept.dart';
import '../theme/app_theme.dart';
import '../widgets/legal_disclaimer_banner.dart';
import '../widgets/status_badge.dart';
import '../widgets/surface_card.dart';

/// Searchable learning hub covering definitions, rights, responsibilities, and steps.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  LegalCategory _selectedCategory = LegalCategory.definition;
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
      case LegalCategory.definition:
        return Icons.menu_book_rounded;
      case LegalCategory.right:
        return Icons.verified_user_outlined;
      case LegalCategory.responsibility:
        return Icons.assignment_turned_in_outlined;
      case LegalCategory.guidance:
        return Icons.alt_route_rounded;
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
              hintText: 'Search definitions, rights, duties...',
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
                      color: selected
                          ? selectedLabelColor
                          : scheme.onSurface,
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
                          'Try searching for "72", "controller", "rights", or "encryption".',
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
                  itemCount: entries.length + 1,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (BuildContext context, int index) {
                    if (index == entries.length) {
                      return const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.xs),
                        child: LegalDisclaimerBanner(),
                      );
                    }
                    final LegalConcept entry = entries[index];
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
              if (e.stepNumber != null) ...<Widget>[
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    '${e.stepNumber}',
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (widget.showCategoryTag) ...<Widget>[
                      PillBadge(
                        label: e.category.singularLabel,
                        color: scheme.secondary,
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(e.title, style: textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      e.summary,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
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
                    'REAL-WORLD EXAMPLE',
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
          ],
        ],
      ),
    );
  }
}
