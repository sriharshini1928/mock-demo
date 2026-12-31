enum ParticipationStatus {
  applied('Applied'),
  accepted('Accepted'),
  declined('Declined'),
  withdrawn('Withdrawn'),
  completed('Completed');

  const ParticipationStatus(this.label);
  final String label;

  static ParticipationStatus fromName(String? value) {
    return ParticipationStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => ParticipationStatus.applied,
    );
  }
}

class Participation {
  const Participation({
    required this.id,
    required this.requestId,
    required this.userId,
    required this.userName,
    required this.status,
    required this.joinedAt,
    this.note = '',
  });

  final String id;
  final String requestId;
  final String userId;
  final String userName;
  final ParticipationStatus status;
  final DateTime joinedAt;
  final String note;

  Participation copyWith({
    ParticipationStatus? status,
    String? note,
  }) {
    return Participation(
      id: id,
      requestId: requestId,
      userId: userId,
      userName: userName,
      status: status ?? this.status,
      joinedAt: joinedAt,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'userId': userId,
        'userName': userName,
        'status': status.name,
        'joinedAt': joinedAt.toIso8601String(),
        'note': note,
      };

  factory Participation.fromJson(Map<String, dynamic> json) {
    return Participation(
      id: json['id'] as String? ?? '',
      requestId: json['requestId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? 'Participant',
      status: ParticipationStatus.fromName(json['status'] as String?),
      joinedAt: DateTime.tryParse(json['joinedAt'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String? ?? '',
    );
  }
}
