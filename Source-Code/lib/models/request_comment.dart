class RequestComment {
  const RequestComment({
    required this.id,
    required this.requestId,
    required this.authorId,
    required this.authorName,
    required this.message,
    required this.createdAt,
    this.isEdited = false,
  });

  final String id;
  final String requestId;
  final String authorId;
  final String authorName;
  final String message;
  final DateTime createdAt;
  final bool isEdited;

  RequestComment copyWith({
    String? message,
    bool? isEdited,
  }) {
    return RequestComment(
      id: id,
      requestId: requestId,
      authorId: authorId,
      authorName: authorName,
      message: message ?? this.message,
      createdAt: createdAt,
      isEdited: isEdited ?? this.isEdited,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'authorId': authorId,
        'authorName': authorName,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'isEdited': isEdited,
      };

  factory RequestComment.fromJson(Map<String, dynamic> json) {
    return RequestComment(
      id: json['id'] as String? ?? '',
      requestId: json['requestId'] as String? ?? '',
      authorId: json['authorId'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Member',
      message: json['message'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      isEdited: json['isEdited'] as bool? ?? false,
    );
  }
}
