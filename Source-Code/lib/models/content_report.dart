enum ReportReason {
  spam('Spam'),
  inappropriate('Inappropriate Content'),
  misleading('Misleading Details'),
  harassment('Harassment'),
  safety('Safety Concern'),
  other('Other');

  const ReportReason(this.label);
  final String label;

  static ReportReason fromName(String? value) {
    return ReportReason.values.firstWhere(
      (r) => r.name == value,
      orElse: () => ReportReason.other,
    );
  }
}

enum ReportStatus {
  submitted('Submitted'),
  underReview('Under Review'),
  resolved('Resolved'),
  dismissed('Dismissed');

  const ReportStatus(this.label);
  final String label;

  static ReportStatus fromName(String? value) {
    return ReportStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => ReportStatus.submitted,
    );
  }
}

class ContentReport {
  const ContentReport({
    required this.id,
    required this.targetId,
    required this.targetType,
    required this.reporterUserId,
    required this.reason,
    required this.status,
    required this.createdAt,
    this.details = '',
  });

  final String id;
  final String targetId;
  final String targetType;
  final String reporterUserId;
  final ReportReason reason;
  final ReportStatus status;
  final DateTime createdAt;
  final String details;

  ContentReport copyWith({
    ReportStatus? status,
    String? details,
  }) {
    return ContentReport(
      id: id,
      targetId: targetId,
      targetType: targetType,
      reporterUserId: reporterUserId,
      reason: reason,
      status: status ?? this.status,
      createdAt: createdAt,
      details: details ?? this.details,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'targetId': targetId,
        'targetType': targetType,
        'reporterUserId': reporterUserId,
        'reason': reason.name,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'details': details,
      };

  factory ContentReport.fromJson(Map<String, dynamic> json) {
    return ContentReport(
      id: json['id'] as String? ?? '',
      targetId: json['targetId'] as String? ?? '',
      targetType: json['targetType'] as String? ?? 'request',
      reporterUserId: json['reporterUserId'] as String? ?? '',
      reason: ReportReason.fromName(json['reason'] as String?),
      status: ReportStatus.fromName(json['status'] as String?),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      details: json['details'] as String? ?? '',
    );
  }
}
