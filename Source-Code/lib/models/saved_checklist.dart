import 'checklist_item.dart';

/// One prioritized follow-up action saved inside a [SavedChecklist].
class SavedFollowUpItem {
  const SavedFollowUpItem({
    required this.itemId,
    required this.title,
    required this.phase,
    required this.priority,
    required this.priorityReason,
    required this.suggestedNextStep,
    required this.actionSteps,
    required this.isDone,
    this.note = '',
  });

  final String itemId;
  final String title;
  final BreachPhase phase;
  final ActionPriority priority;
  final String priorityReason;
  final String suggestedNextStep;
  final List<String> actionSteps;
  final bool isDone;
  final String note;

  SavedFollowUpItem copyWith({
    bool? isDone,
    String? note,
  }) {
    return SavedFollowUpItem(
      itemId: itemId,
      title: title,
      phase: phase,
      priority: priority,
      priorityReason: priorityReason,
      suggestedNextStep: suggestedNextStep,
      actionSteps: actionSteps,
      isDone: isDone ?? this.isDone,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'itemId': itemId,
      'title': title,
      'phase': phase.name,
      'priority': priority.name,
      'priorityReason': priorityReason,
      'suggestedNextStep': suggestedNextStep,
      'actionSteps': actionSteps,
      'isDone': isDone,
      'note': note,
    };
  }

  factory SavedFollowUpItem.fromJson(Map<String, dynamic> json) {
    final String phaseName = (json['phase'] as String?) ?? 'identification';
    final List<dynamic> rawSteps =
        (json['actionSteps'] as List<dynamic>?) ?? const <dynamic>[];
    return SavedFollowUpItem(
      itemId: (json['itemId'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Follow-up Action',
      phase: BreachPhaseX.fromName(phaseName),
      priority:
          ActionPriorityX.fromName((json['priority'] as String?) ?? 'medium'),
      priorityReason: (json['priorityReason'] as String?) ??
          'Prioritized based on potential data exposure impact.',
      suggestedNextStep: (json['suggestedNextStep'] as String?) ??
          'Review and complete this response step.',
      actionSteps: rawSteps.map((dynamic e) => e.toString()).toList(),
      isDone: (json['isDone'] as bool?) ?? false,
      note: (json['note'] as String?) ?? '',
    );
  }
}

/// A persisted assessment snapshot + prioritized follow-up checklist.
class SavedChecklist {
  const SavedChecklist({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.completionPercent,
    required this.statusLabel,
    required this.completedCountAtSave,
    required this.notCompletedCountAtSave,
    required this.notApplicableCountAtSave,
    required this.isSubmittedAssessment,
    required this.answersSnapshot,
    required this.items,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int completionPercent;
  final String statusLabel;
  final int completedCountAtSave;
  final int notCompletedCountAtSave;
  final int notApplicableCountAtSave;
  final bool isSubmittedAssessment;
  final Map<String, AssessmentStatus> answersSnapshot;
  final List<SavedFollowUpItem> items;

  int get completedCount =>
      items.where((SavedFollowUpItem item) => item.isDone).length;

  int get pendingCount => items.length - completedCount;

  double get completionProgress =>
      items.isEmpty ? 1.0 : completedCount / items.length;

  String get currentStatus {
    if (!isSubmittedAssessment) return 'In Progress (Draft)';
    if (items.isEmpty || pendingCount == 0) return 'Completed';
    return 'Follow-Up Active';
  }

  SavedChecklist copyWith({
    String? title,
    DateTime? updatedAt,
    List<SavedFollowUpItem>? items,
  }) {
    return SavedChecklist(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completionPercent: completionPercent,
      statusLabel: statusLabel,
      completedCountAtSave: completedCountAtSave,
      notCompletedCountAtSave: notCompletedCountAtSave,
      notApplicableCountAtSave: notApplicableCountAtSave,
      isSubmittedAssessment: isSubmittedAssessment,
      answersSnapshot: answersSnapshot,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'completionPercent': completionPercent,
      'statusLabel': statusLabel,
      'completedCountAtSave': completedCountAtSave,
      'notCompletedCountAtSave': notCompletedCountAtSave,
      'notApplicableCountAtSave': notApplicableCountAtSave,
      'isSubmittedAssessment': isSubmittedAssessment,
      'answersSnapshot': answersSnapshot.map(
        (String k, AssessmentStatus v) => MapEntry<String, String>(k, v.name),
      ),
      'items': items.map((SavedFollowUpItem i) => i.toJson()).toList(),
    };
  }

  factory SavedChecklist.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems =
        (json['items'] as List<dynamic>?) ?? const <dynamic>[];
    final Map<String, dynamic> rawAnswers =
        (json['answersSnapshot'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
    final DateTime fallback = DateTime.now();
    return SavedChecklist(
      id: (json['id'] as String?) ?? fallback.millisecondsSinceEpoch.toString(),
      title: (json['title'] as String?) ?? 'Follow-Up Checklist',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          fallback,
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          fallback,
      completionPercent: (json['completionPercent'] as int?) ??
          (json['readinessPercent'] as int?) ??
          0,
      statusLabel: (json['statusLabel'] as String?) ??
          (json['readinessLabel'] as String?) ??
          'Educational Assessment',
      completedCountAtSave: (json['completedCountAtSave'] as int?) ?? 0,
      notCompletedCountAtSave: (json['notCompletedCountAtSave'] as int?) ?? 0,
      notApplicableCountAtSave: (json['notApplicableCountAtSave'] as int?) ?? 0,
      isSubmittedAssessment: (json['isSubmittedAssessment'] as bool?) ?? true,
      answersSnapshot: rawAnswers.map(
        (String k, dynamic v) =>
            MapEntry<String, AssessmentStatus>(k, AssessmentStatusX.fromName(v.toString())),
      ),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(SavedFollowUpItem.fromJson)
          .toList(),
    );
  }
}
