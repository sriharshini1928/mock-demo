import 'service_category.dart';

enum RequestStatus {
  open('Open'),
  assigned('Assigned'),
  inProgress('In Progress'),
  resolved('Resolved'),
  completed('Completed'),
  cancelled('Cancelled');

  const RequestStatus(this.label);
  final String label;

  bool get isTerminal =>
      this == RequestStatus.resolved ||
      this == RequestStatus.completed ||
      this == RequestStatus.cancelled;

  static RequestStatus fromName(String? value) {
    return RequestStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => RequestStatus.open,
    );
  }
}

enum RequestPriority {
  low('Low'),
  medium('Medium'),
  high('High'),
  urgent('Urgent');

  const RequestPriority(this.label);
  final String label;

  static RequestPriority fromName(String? value) {
    return RequestPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => RequestPriority.medium,
    );
  }
}

class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.priority,
    required this.createdByUserId,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
    this.scheduledFor,
    this.assignedToUserId,
    this.estimatedBudget = 0.0,
    this.maxParticipants = 1,
    this.tags = const [],
  });

  final String id;
  final String title;
  final String description;
  final ServiceCategory category;
  final RequestStatus status;
  final RequestPriority priority;
  final String createdByUserId;
  final String location;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? scheduledFor;
  final String? assignedToUserId;
  final double estimatedBudget;
  final int maxParticipants;
  final List<String> tags;

  ServiceRequest copyWith({
    String? id,
    String? title,
    String? description,
    ServiceCategory? category,
    RequestStatus? status,
    RequestPriority? priority,
    String? createdByUserId,
    String? location,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? scheduledFor,
    String? assignedToUserId,
    double? estimatedBudget,
    int? maxParticipants,
    List<String>? tags,
  }) {
    return ServiceRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      assignedToUserId: assignedToUserId ?? this.assignedToUserId,
      estimatedBudget: estimatedBudget ?? this.estimatedBudget,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'status': status.name,
        'priority': priority.name,
        'createdByUserId': createdByUserId,
        'location': location,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'scheduledFor': scheduledFor?.toIso8601String(),
        'assignedToUserId': assignedToUserId,
        'estimatedBudget': estimatedBudget,
        'maxParticipants': maxParticipants,
        'tags': tags,
      };

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Service Request',
      description: json['description'] as String? ?? '',
      category: ServiceCategory.fromName(json['category'] as String?),
      status: RequestStatus.fromName(json['status'] as String?),
      priority: RequestPriority.fromName(json['priority'] as String?),
      createdByUserId: json['createdByUserId'] as String? ?? '',
      location: json['location'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      scheduledFor: json['scheduledFor'] != null
          ? DateTime.tryParse(json['scheduledFor'] as String)
          : null,
      assignedToUserId: json['assignedToUserId'] as String?,
      estimatedBudget: (json['estimatedBudget'] as num?)?.toDouble() ?? 0.0,
      maxParticipants: (json['maxParticipants'] as num?)?.toInt() ?? 1,
      tags: (json['tags'] as List<dynamic>?)?.whereType<String>().toList() ?? const [],
    );
  }
}
