/// The 7 structured categories of the Data Breach Response Checklist assessment.
enum BreachPhase {
  identification,
  containment,
  investigation,
  impactAssessment,
  notification,
  recovery,
  prevention,
}

extension BreachPhaseX on BreachPhase {
  String get label {
    switch (this) {
      case BreachPhase.identification:
        return 'Identification';
      case BreachPhase.containment:
        return 'Containment';
      case BreachPhase.investigation:
        return 'Investigation';
      case BreachPhase.impactAssessment:
        return 'Impact Assessment';
      case BreachPhase.notification:
        return 'Notification';
      case BreachPhase.recovery:
        return 'Recovery';
      case BreachPhase.prevention:
        return 'Prevention';
    }
  }

  String get fullTitle {
    switch (this) {
      case BreachPhase.identification:
        return '1. Identification';
      case BreachPhase.containment:
        return '2. Containment';
      case BreachPhase.investigation:
        return '3. Investigation';
      case BreachPhase.impactAssessment:
        return '4. Impact Assessment';
      case BreachPhase.notification:
        return '5. Notification';
      case BreachPhase.recovery:
        return '6. Recovery';
      case BreachPhase.prevention:
        return '7. Prevention';
    }
  }

  static BreachPhase fromName(String name) {
    switch (name) {
      case 'detect':
        return BreachPhase.identification;
      case 'contain':
        return BreachPhase.containment;
      case 'assess':
        return BreachPhase.impactAssessment;
      case 'notify':
        return BreachPhase.notification;
      case 'recover':
        return BreachPhase.recovery;
      default:
        return BreachPhase.values.firstWhere(
          (BreachPhase p) => p.name == name,
          orElse: () => BreachPhase.identification,
        );
    }
  }
}

/// Explainable urgency tier for missing (Not Completed) actions.
enum ActionPriority {
  high,
  medium,
  low,
}

extension ActionPriorityX on ActionPriority {
  String get label {
    switch (this) {
      case ActionPriority.high:
        return 'High';
      case ActionPriority.medium:
        return 'Medium';
      case ActionPriority.low:
        return 'Low';
    }
  }

  /// Lower number = higher priority when sorting.
  int get sortOrder {
    switch (this) {
      case ActionPriority.high:
        return 0;
      case ActionPriority.medium:
        return 1;
      case ActionPriority.low:
        return 2;
    }
  }

  static ActionPriority fromName(String name) {
    if (name == 'critical') return ActionPriority.high;
    return ActionPriority.values.firstWhere(
      (ActionPriority p) => p.name == name,
      orElse: () => ActionPriority.medium,
    );
  }
}

/// Response options for each checklist assessment question.
enum AssessmentStatus {
  notAssessed,
  completed,
  notCompleted,
  notApplicable,
}

extension AssessmentStatusX on AssessmentStatus {
  String get label {
    switch (this) {
      case AssessmentStatus.notAssessed:
        return 'Unanswered';
      case AssessmentStatus.completed:
        return 'Completed';
      case AssessmentStatus.notCompleted:
        return 'Not Completed';
      case AssessmentStatus.notApplicable:
        return 'Not Applicable';
    }
  }

  bool get isAnswered => this != AssessmentStatus.notAssessed;
  bool get isMissingAction => this == AssessmentStatus.notCompleted;

  static AssessmentStatus fromName(String name) {
    switch (name) {
      case 'complete':
        return AssessmentStatus.completed;
      case 'missing':
      case 'partial':
        return AssessmentStatus.notCompleted;
      default:
        return AssessmentStatus.values.firstWhere(
          (AssessmentStatus s) => s.name == name,
          orElse: () => AssessmentStatus.notAssessed,
        );
    }
  }
}

/// A single structured Data Breach Response Checklist assessment question.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.phase,
    required this.question,
    required this.title,
    required this.guidance,
    required this.priority,
    required this.priorityReason,
    required this.suggestedNextStep,
    required this.actionSteps,
  });

  final String id;
  final BreachPhase phase;
  final String question;
  final String title;
  final String guidance;
  final ActionPriority priority;
  final String priorityReason;
  final String suggestedNextStep;
  final List<String> actionSteps;
}
