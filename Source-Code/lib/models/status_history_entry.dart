import 'service_request.dart';

class StatusHistoryEntry {
  const StatusHistoryEntry({
    required this.id,
    required this.requestId,
    required this.fromStatus,
    required this.toStatus,
    required this.changedByUserId,
    required this.changedByName,
    required this.changedAt,
    this.note = '',
  });

  final String id;
  final String requestId;
  final RequestStatus? fromStatus;
  final RequestStatus toStatus;
  final String changedByUserId;
  final String changedByName;
  final DateTime changedAt;
  final String note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'fromStatus': fromStatus?.name,
        'toStatus': toStatus.name,
        'changedByUserId': changedByUserId,
        'changedByName': changedByName,
        'changedAt': changedAt.toIso8601String(),
        'note': note,
      };

  factory StatusHistoryEntry.fromJson(Map<String, dynamic> json) {
    return StatusHistoryEntry(
      id: json['id'] as String? ?? '',
      requestId: json['requestId'] as String? ?? '',
      fromStatus: json['fromStatus'] != null
          ? RequestStatus.fromName(json['fromStatus'] as String)
          : null,
      toStatus: RequestStatus.fromName(json['toStatus'] as String?),
      changedByUserId: json['changedByUserId'] as String? ?? '',
      changedByName: json['changedByName'] as String? ?? 'System',
      changedAt: DateTime.tryParse(json['changedAt'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String? ?? '',
    );
  }
}
