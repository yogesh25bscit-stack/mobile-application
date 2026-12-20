/// The 7 structured categories in the Legal Awareness learning hub.
enum LegalCategory {
  understanding,
  types,
  definitions,
  rights,
  responsibilities,
  practices,
  action,
}

extension LegalCategoryX on LegalCategory {
  String get label {
    switch (this) {
      case LegalCategory.understanding:
        return 'Understanding Breaches';
      case LegalCategory.types:
        return 'Types of Breaches';
      case LegalCategory.definitions:
        return 'Legal Definitions';
      case LegalCategory.rights:
        return 'Individual Rights';
      case LegalCategory.responsibilities:
        return 'Responsibilities';
      case LegalCategory.practices:
        return 'Protection Practices';
      case LegalCategory.action:
        return 'What to Do';
    }
  }

  String get singularLabel {
    switch (this) {
      case LegalCategory.understanding:
        return 'Understanding';
      case LegalCategory.types:
        return 'Breach Type';
      case LegalCategory.definitions:
        return 'Legal Definition';
      case LegalCategory.rights:
        return 'Individual Right';
      case LegalCategory.responsibilities:
        return 'Responsibility';
      case LegalCategory.practices:
        return 'Protection Practice';
      case LegalCategory.action:
        return 'Action Step';
    }
  }
}

/// An educational entry explaining a data breach concept, type, right, or duty.
class LegalConcept {
  const LegalConcept({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.details,
    required this.example,
    required this.whyItMatters,
    this.jurisdictionNote,
  });

  final String id;
  final LegalCategory category;
  final String title;
  final String summary;
  final String details;
  final String example;
  final String whyItMatters;

  /// Clarifies when a topic depends on local/regional law vs general awareness.
  final String? jurisdictionNote;
}
