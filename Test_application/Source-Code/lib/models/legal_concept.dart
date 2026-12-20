/// Categories in the Legal Awareness learning library.
enum LegalCategory {
  definition,
  right,
  responsibility,
  guidance,
}

extension LegalCategoryX on LegalCategory {
  String get label {
    switch (this) {
      case LegalCategory.definition:
        return 'Definitions';
      case LegalCategory.right:
        return 'Rights';
      case LegalCategory.responsibility:
        return 'Responsibilities';
      case LegalCategory.guidance:
        return 'Guidance';
    }
  }

  String get singularLabel {
    switch (this) {
      case LegalCategory.definition:
        return 'Definition';
      case LegalCategory.right:
        return 'Right';
      case LegalCategory.responsibility:
        return 'Responsibility';
      case LegalCategory.guidance:
        return 'Response Step';
    }
  }
}

/// An educational entry explaining a data breach concept, right, duty, or step.
class LegalConcept {
  const LegalConcept({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.details,
    required this.example,
    required this.whyItMatters,
    this.stepNumber,
  });

  final String id;
  final LegalCategory category;
  final String title;
  final String summary;
  final String details;
  final String example;
  final String whyItMatters;
  final int? stepNumber;
}
