import 'package:flutter/material.dart';

import '../data/legal_content.dart';
import '../models/legal_concept.dart';
import '../widgets/legal_disclaimer_banner.dart';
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
    final List<LegalConcept> entries = _filteredEntries();

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: LegalCategory.values.map((LegalCategory category) {
                final bool selected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(
                      _iconForCategory(category),
                      size: 16,
                      color: selected
                          ? scheme.onSecondaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    label: Text(category.label),
                    selected: selected,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                  ),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 6),
        Expanded(
          child: entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.search_off_rounded,
                            size: 42, color: scheme.outline),
                        const SizedBox(height: 10),
                        Text(
                          'No matching topics found.',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Try searching for "72", "controller", "rights", or "encryption".',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  itemCount: entries.length + 1,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    if (index == entries.length) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 6),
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
    final LegalConcept e = widget.entry;

    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      onTap: () => setState(() => _expanded = !_expanded),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (e.stepNumber != null) ...<Widget>[
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${e.stepNumber}',
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (widget.showCategoryTag) ...<Widget>[
                      Text(
                        e.category.singularLabel.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      e.title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.summary,
                      style: TextStyle(
                        fontSize: 13.3,
                        height: 1.38,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                _expanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          if (_expanded) ...<Widget>[
            const SizedBox(height: 12),
            Divider(height: 1, color: scheme.outlineVariant.withAlpha(110)),
            const SizedBox(height: 12),
            Text(
              e.details,
              style: TextStyle(
                fontSize: 13.3,
                height: 1.45,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withAlpha(130),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Example',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    e.example,
                    style: TextStyle(
                      fontSize: 12.8,
                      height: 1.35,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.shield_outlined, size: 16, color: scheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Why it matters: ${e.whyItMatters}',
                    style: TextStyle(
                      fontSize: 12.6,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                      color: scheme.primary,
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
