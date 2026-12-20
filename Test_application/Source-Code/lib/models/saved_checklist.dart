import 'checklist_item.dart';

/// One prioritized follow-up action saved inside a [SavedChecklist].
class SavedFollowUpItem {
  const SavedFollowUpItem({
    required this.itemId,
    required this.title,
    required this.phase,
    required this.priority,
    required this.dueWindow,
    required this.originalStatus,
    required this.actionSteps,
    required this.isDone,
    this.note = '',
  });

  final String itemId;
  final String title;
  final BreachPhase phase;
  final ActionPriority priority;
  final String dueWindow;
  final AssessmentStatus originalStatus;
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
      dueWindow: dueWindow,
      originalStatus: originalStatus,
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
      'dueWindow': dueWindow,
      'originalStatus': originalStatus.name,
      'actionSteps': actionSteps,
      'isDone': isDone,
      'note': note,
    };
  }

  factory SavedFollowUpItem.fromJson(Map<String, dynamic> json) {
    final String phaseName = (json['phase'] as String?) ?? 'detect';
    final BreachPhase phase = BreachPhase.values.firstWhere(
      (BreachPhase p) => p.name == phaseName,
      orElse: () => BreachPhase.detect,
    );
    final List<dynamic> rawSteps =
        (json['actionSteps'] as List<dynamic>?) ?? const <dynamic>[];
    return SavedFollowUpItem(
      itemId: (json['itemId'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Follow-up Action',
      phase: phase,
      priority:
          ActionPriorityX.fromName((json['priority'] as String?) ?? 'medium'),
      dueWindow: (json['dueWindow'] as String?) ?? 'As soon as possible',
      originalStatus: AssessmentStatusX.fromName(
        (json['originalStatus'] as String?) ?? 'missing',
      ),
      actionSteps: rawSteps.map((dynamic e) => e.toString()).toList(),
      isDone: (json['isDone'] as bool?) ?? false,
      note: (json['note'] as String?) ?? '',
    );
  }
}

/// A persisted prioritized follow-up checklist created from assessment results.
class SavedChecklist {
  const SavedChecklist({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.readinessPercent,
    required this.readinessLabel,
    required this.items,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int readinessPercent;
  final String readinessLabel;
  final List<SavedFollowUpItem> items;

  int get completedCount =>
      items.where((SavedFollowUpItem item) => item.isDone).length;

  int get pendingCount => items.length - completedCount;

  double get completionProgress =>
      items.isEmpty ? 1.0 : completedCount / items.length;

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
      readinessPercent: readinessPercent,
      readinessLabel: readinessLabel,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'readinessPercent': readinessPercent,
      'readinessLabel': readinessLabel,
      'items': items.map((SavedFollowUpItem i) => i.toJson()).toList(),
    };
  }

  factory SavedChecklist.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems =
        (json['items'] as List<dynamic>?) ?? const <dynamic>[];
    final DateTime fallback = DateTime.now();
    return SavedChecklist(
      id: (json['id'] as String?) ?? fallback.millisecondsSinceEpoch.toString(),
      title: (json['title'] as String?) ?? 'Follow-Up Checklist',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          fallback,
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          fallback,
      readinessPercent: (json['readinessPercent'] as int?) ?? 0,
      readinessLabel: (json['readinessLabel'] as String?) ?? 'Needs Attention',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(SavedFollowUpItem.fromJson)
          .toList(),
    );
  }
}
