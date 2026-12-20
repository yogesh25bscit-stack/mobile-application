/// Structured stages of a data breach response lifecycle.
enum BreachPhase {
  detect,
  contain,
  assess,
  notify,
  recover,
}

extension BreachPhaseX on BreachPhase {
  String get label {
    switch (this) {
      case BreachPhase.detect:
        return 'Detect';
      case BreachPhase.contain:
        return 'Contain';
      case BreachPhase.assess:
        return 'Assess';
      case BreachPhase.notify:
        return 'Notify';
      case BreachPhase.recover:
        return 'Recover';
    }
  }

  String get fullTitle {
    switch (this) {
      case BreachPhase.detect:
        return '1. Detect & Verify';
      case BreachPhase.contain:
        return '2. Contain & Preserve';
      case BreachPhase.assess:
        return '3. Assess Risk & Scope';
      case BreachPhase.notify:
        return '4. Notify & Communicate';
      case BreachPhase.recover:
        return '5. Recover & Review';
    }
  }
}

/// Urgency tier for ranking missing or incomplete response actions.
enum ActionPriority {
  critical,
  high,
  medium,
}

extension ActionPriorityX on ActionPriority {
  String get label {
    switch (this) {
      case ActionPriority.critical:
        return 'Critical';
      case ActionPriority.high:
        return 'High';
      case ActionPriority.medium:
        return 'Medium';
    }
  }

  /// Lower number = higher urgency when sorting.
  int get sortOrder {
    switch (this) {
      case ActionPriority.critical:
        return 0;
      case ActionPriority.high:
        return 1;
      case ActionPriority.medium:
        return 2;
    }
  }

  static ActionPriority fromName(String name) {
    return ActionPriority.values.firstWhere(
      (ActionPriority p) => p.name == name,
      orElse: () => ActionPriority.medium,
    );
  }
}

/// Self-assessment rating for each breach response checklist item.
enum AssessmentStatus {
  notAssessed,
  complete,
  partial,
  missing,
}

extension AssessmentStatusX on AssessmentStatus {
  String get label {
    switch (this) {
      case AssessmentStatus.notAssessed:
        return 'Not Assessed';
      case AssessmentStatus.complete:
        return 'Complete';
      case AssessmentStatus.partial:
        return 'Partial';
      case AssessmentStatus.missing:
        return 'Missing';
    }
  }

  double get scoreWeight {
    switch (this) {
      case AssessmentStatus.complete:
        return 1.0;
      case AssessmentStatus.partial:
        return 0.5;
      case AssessmentStatus.missing:
      case AssessmentStatus.notAssessed:
        return 0.0;
    }
  }

  bool get needsFollowUp =>
      this == AssessmentStatus.missing || this == AssessmentStatus.partial;

  static AssessmentStatus fromName(String name) {
    return AssessmentStatus.values.firstWhere(
      (AssessmentStatus s) => s.name == name,
      orElse: () => AssessmentStatus.notAssessed,
    );
  }
}

/// A single structured data breach response checklist item.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.phase,
    required this.title,
    required this.description,
    required this.rationale,
    required this.priority,
    required this.dueWindow,
    required this.actionSteps,
  });

  final String id;
  final BreachPhase phase;
  final String title;
  final String description;
  final String rationale;
  final ActionPriority priority;
  final String dueWindow;
  final List<String> actionSteps;
}
