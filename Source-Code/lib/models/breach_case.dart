import 'checklist_item.dart';

/// Lifecycle status of a tracked breach case.
enum CaseStatus {
  open,
  inProgress,
  resolved,
}

extension CaseStatusX on CaseStatus {
  String get label {
    switch (this) {
      case CaseStatus.open:
        return 'Open';
      case CaseStatus.inProgress:
        return 'In progress';
      case CaseStatus.resolved:
        return 'Resolved';
    }
  }

  bool get isActive => this != CaseStatus.resolved;

  static CaseStatus fromName(String? name) {
    return CaseStatus.values.firstWhere(
      (CaseStatus s) => s.name == name,
      orElse: () => CaseStatus.open,
    );
  }
}

/// Quick-pick incident types when starting a new case.
enum IncidentType {
  lostDevice,
  phishing,
  passwordLeaked,
  accountHacked,
  malware,
  wrongRecipient,
  notSure,
}

extension IncidentTypeX on IncidentType {
  String get label {
    switch (this) {
      case IncidentType.lostDevice:
        return 'Lost or stolen device';
      case IncidentType.phishing:
        return 'Phishing';
      case IncidentType.passwordLeaked:
        return 'Password leaked';
      case IncidentType.accountHacked:
        return 'Account hacked';
      case IncidentType.malware:
        return 'Malware or ransomware';
      case IncidentType.wrongRecipient:
        return 'Sent to wrong person';
      case IncidentType.notSure:
        return 'Not sure what happened';
    }
  }

  String get shortSummary {
    switch (this) {
      case IncidentType.lostDevice:
        return 'A phone, laptop, or tablet is missing or stolen.';
      case IncidentType.phishing:
        return 'You clicked a suspicious link, replied, or shared a code.';
      case IncidentType.passwordLeaked:
        return 'A warning says your login details appeared in a leak.';
      case IncidentType.accountHacked:
        return 'Someone signed into your email, social, or bank account.';
      case IncidentType.malware:
        return 'A device shows pop-ups, locks files, or acts strangely.';
      case IncidentType.wrongRecipient:
        return 'An email, message, or file went to the wrong recipient.';
      case IncidentType.notSure:
        return 'Something feels wrong and you want a safe step-by-step plan.';
    }
  }

  static IncidentType fromName(String? name) {
    return IncidentType.values.firstWhere(
      (IncidentType t) => t.name == name,
      orElse: () => IncidentType.notSure,
    );
  }
}

/// Categories of data that may have been exposed in a breach.
enum ExposedDataType {
  passwords,
  email,
  phone,
  bankCard,
  governmentId,
  health,
  photosFiles,
  businessCustomer,
  unknown,
}

extension ExposedDataTypeX on ExposedDataType {
  String get label {
    switch (this) {
      case ExposedDataType.passwords:
        return 'Passwords';
      case ExposedDataType.email:
        return 'Email';
      case ExposedDataType.phone:
        return 'Phone number';
      case ExposedDataType.bankCard:
        return 'Bank or card details';
      case ExposedDataType.governmentId:
        return 'Government ID numbers';
      case ExposedDataType.health:
        return 'Health data';
      case ExposedDataType.photosFiles:
        return 'Photos or files';
      case ExposedDataType.businessCustomer:
        return 'Business or customer data';
      case ExposedDataType.unknown:
        return "I don't know";
    }
  }

  String get plainExplanation {
    switch (this) {
      case ExposedDataType.passwords:
        return 'Login passwords or OTPs that let someone enter your accounts.';
      case ExposedDataType.email:
        return 'Your email address or inbox messages (used for resets & spam).';
      case ExposedDataType.phone:
        return 'Your mobile number, SMS messages, or WhatsApp-style contacts.';
      case ExposedDataType.bankCard:
        return 'Bank account numbers, UPI IDs, debit/credit cards, or CVV.';
      case ExposedDataType.governmentId:
        return 'IDs such as Aadhaar, PAN, passport, driver license, or SSN.';
      case ExposedDataType.health:
        return 'Medical reports, prescriptions, clinic records, or insurance IDs.';
      case ExposedDataType.photosFiles:
        return 'Personal photos, videos, PDFs, or cloud drive documents.';
      case ExposedDataType.businessCustomer:
        return 'Client lists, invoices, employee info, or order details.';
      case ExposedDataType.unknown:
        return 'Not sure yet. We will give you safe steps to check and protect yourself.';
    }
  }

  ActionPriority get riskLevel {
    switch (this) {
      case ExposedDataType.bankCard:
      case ExposedDataType.passwords:
      case ExposedDataType.governmentId:
      case ExposedDataType.businessCustomer:
        return ActionPriority.high;
      case ExposedDataType.health:
      case ExposedDataType.photosFiles:
      case ExposedDataType.unknown:
        return ActionPriority.medium;
      case ExposedDataType.email:
      case ExposedDataType.phone:
        return ActionPriority.low;
    }
  }

  String get riskLabel => '${riskLevel.label} risk';

  static ExposedDataType fromName(String? name) {
    return ExposedDataType.values.firstWhere(
      (ExposedDataType e) => e.name == name,
      orElse: () => ExposedDataType.unknown,
    );
  }
}

/// One actionable step inside a [BreachCase] action plan.
class CaseAction {
  const CaseAction({
    required this.id,
    required this.stepKey,
    required this.title,
    required this.why,
    required this.explanation,
    required this.priority,
    required this.priorityReason,
    this.done = false,
    this.doneAt,
  });

  final String id;
  final String stepKey;
  final String title;
  final String why;
  final String explanation;
  final ActionPriority priority;
  final String priorityReason;
  final bool done;
  final DateTime? doneAt;

  CaseAction copyWith({
    bool? done,
    DateTime? doneAt,
    bool clearDoneAt = false,
  }) {
    return CaseAction(
      id: id,
      stepKey: stepKey,
      title: title,
      why: why,
      explanation: explanation,
      priority: priority,
      priorityReason: priorityReason,
      done: done ?? this.done,
      doneAt: clearDoneAt ? null : (doneAt ?? this.doneAt),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'stepKey': stepKey,
      'title': title,
      'why': why,
      'explanation': explanation,
      'priority': priority.name,
      'priorityReason': priorityReason,
      'done': done,
      'doneAt': doneAt?.toIso8601String(),
    };
  }

  factory CaseAction.fromJson(Map<String, dynamic> json) {
    return CaseAction(
      id: (json['id'] as String?) ?? '',
      stepKey: (json['stepKey'] as String?) ?? 'identify',
      title: (json['title'] as String?) ?? 'Action step',
      why: (json['why'] as String?) ?? '',
      explanation: (json['explanation'] as String?) ?? '',
      priority: ActionPriorityX.fromName((json['priority'] as String?) ?? 'medium'),
      priorityReason: (json['priorityReason'] as String?) ?? '',
      done: (json['done'] as bool?) ?? false,
      doneAt: json['doneAt'] == null
          ? null
          : DateTime.tryParse(json['doneAt'].toString()),
    );
  }
}

/// Event types tracked inside both case timelines and the unified Me history.
enum HistoryEventType {
  caseCreated,
  stepCompleted,
  noteAdded,
  evidenceAdded,
  statusChanged,
  dataUpdated,
  caseResolved,
  assessmentCompleted,
}

extension HistoryEventTypeX on HistoryEventType {
  String get label {
    switch (this) {
      case HistoryEventType.caseCreated:
        return 'Case created';
      case HistoryEventType.stepCompleted:
        return 'Step completed';
      case HistoryEventType.noteAdded:
        return 'Note added';
      case HistoryEventType.evidenceAdded:
        return 'Evidence saved';
      case HistoryEventType.statusChanged:
        return 'Status changed';
      case HistoryEventType.dataUpdated:
        return 'Exposed data updated';
      case HistoryEventType.caseResolved:
        return 'Case resolved';
      case HistoryEventType.assessmentCompleted:
        return 'Assessment completed';
    }
  }

  static HistoryEventType fromName(String? name) {
    return HistoryEventType.values.firstWhere(
      (HistoryEventType t) => t.name == name,
      orElse: () => HistoryEventType.noteAdded,
    );
  }
}

/// A timestamped event for a case timeline or the unified Me history feed.
class HistoryEvent {
  const HistoryEvent({
    required this.id,
    required this.type,
    this.caseId,
    this.assessmentId,
    required this.message,
    required this.timestamp,
  });

  final String id;
  final HistoryEventType type;
  final String? caseId;
  final String? assessmentId;
  final String message;
  final DateTime timestamp;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'caseId': caseId,
      'assessmentId': assessmentId,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory HistoryEvent.fromJson(Map<String, dynamic> json) {
    return HistoryEvent(
      id: (json['id'] as String?) ?? '',
      type: HistoryEventTypeX.fromName(json['type'] as String?),
      caseId: json['caseId'] as String?,
      assessmentId: json['assessmentId'] as String?,
      message: (json['message'] as String?) ?? '',
      timestamp: DateTime.tryParse((json['timestamp'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

/// One breach situation tracked from "worried" to "resolved".
class BreachCase {
  const BreachCase({
    required this.id,
    required this.title,
    required this.incidentType,
    required this.exposedData,
    required this.dataUnknown,
    required this.status,
    required this.actions,
    this.notes = const <String>[],
    this.evidence = const <String>[],
    this.events = const <HistoryEvent>[],
    required this.createdAt,
    required this.updatedAt,
    this.resolvedAt,
  });

  final String id;
  final String title;
  final IncidentType incidentType;
  final List<ExposedDataType> exposedData;
  final bool dataUnknown;
  final CaseStatus status;
  final List<CaseAction> actions;
  final List<String> notes;
  final List<String> evidence;
  final List<HistoryEvent> events;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;

  int get completedActionsCount =>
      actions.where((CaseAction a) => a.done).length;

  int get pendingActionsCount => actions.length - completedActionsCount;

  double get progress =>
      actions.isEmpty ? 1.0 : completedActionsCount / actions.length;

  int get progressPercent => (progress * 100).round();

  List<CaseAction> get sortedActions {
    final List<CaseAction> copy = List<CaseAction>.from(actions);
    copy.sort((CaseAction a, CaseAction b) {
      if (a.done != b.done) return a.done ? 1 : -1;
      return a.priority.sortOrder.compareTo(b.priority.sortOrder);
    });
    return copy;
  }

  BreachCase copyWith({
    String? title,
    IncidentType? incidentType,
    List<ExposedDataType>? exposedData,
    bool? dataUnknown,
    CaseStatus? status,
    List<CaseAction>? actions,
    List<String>? notes,
    List<String>? evidence,
    List<HistoryEvent>? events,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    bool clearResolvedAt = false,
  }) {
    return BreachCase(
      id: id,
      title: title ?? this.title,
      incidentType: incidentType ?? this.incidentType,
      exposedData: exposedData ?? this.exposedData,
      dataUnknown: dataUnknown ?? this.dataUnknown,
      status: status ?? this.status,
      actions: actions ?? this.actions,
      notes: notes ?? this.notes,
      evidence: evidence ?? this.evidence,
      events: events ?? this.events,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: clearResolvedAt ? null : (resolvedAt ?? this.resolvedAt),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'incidentType': incidentType.name,
      'exposedData': exposedData.map((ExposedDataType e) => e.name).toList(),
      'dataUnknown': dataUnknown,
      'status': status.name,
      'actions': actions.map((CaseAction a) => a.toJson()).toList(),
      'notes': notes,
      'evidence': evidence,
      'events': events.map((HistoryEvent e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
    };
  }

  factory BreachCase.fromJson(Map<String, dynamic> json) {
    final DateTime fallback = DateTime.now();
    final List<dynamic> rawExposed =
        (json['exposedData'] as List<dynamic>?) ?? const <dynamic>[];
    final List<dynamic> rawActions =
        (json['actions'] as List<dynamic>?) ?? const <dynamic>[];
    final List<dynamic> rawNotes =
        (json['notes'] as List<dynamic>?) ?? const <dynamic>[];
    final List<dynamic> rawEvidence =
        (json['evidence'] as List<dynamic>?) ?? const <dynamic>[];
    final List<dynamic> rawEvents =
        (json['events'] as List<dynamic>?) ?? const <dynamic>[];

    return BreachCase(
      id: (json['id'] as String?) ?? fallback.microsecondsSinceEpoch.toString(),
      title: (json['title'] as String?) ?? 'Breach Case',
      incidentType: IncidentTypeX.fromName(json['incidentType'] as String?),
      exposedData: rawExposed
          .map((dynamic e) => ExposedDataTypeX.fromName(e.toString()))
          .toList(),
      dataUnknown: (json['dataUnknown'] as bool?) ?? false,
      status: CaseStatusX.fromName(json['status'] as String?),
      actions: rawActions
          .whereType<Map<String, dynamic>>()
          .map(CaseAction.fromJson)
          .toList(),
      notes: rawNotes.map((dynamic e) => e.toString()).toList(),
      evidence: rawEvidence.map((dynamic e) => e.toString()).toList(),
      events: rawEvents
          .whereType<Map<String, dynamic>>()
          .map(HistoryEvent.fromJson)
          .toList(),
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          fallback,
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          fallback,
      resolvedAt: json['resolvedAt'] == null
          ? null
          : DateTime.tryParse(json['resolvedAt'].toString()),
    );
  }
}
