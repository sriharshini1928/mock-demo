enum UserRole {
  member('Member'),
  volunteer('Volunteer'),
  provider('Provider'),
  moderator('Moderator');

  const UserRole(this.label);
  final String label;

  static UserRole fromName(String? value) {
    return UserRole.values.firstWhere(
      (r) => r.name == value,
      orElse: () => UserRole.member,
    );
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.joinedAt,
    this.phone = '',
    this.location = '',
    this.bio = '',
    this.avatarUrl,
    this.completedJobs = 0,
    this.rating = 5.0,
    this.isVerified = false,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final DateTime joinedAt;
  final String phone;
  final String location;
  final String bio;
  final String? avatarUrl;
  final int completedJobs;
  final double rating;
  final bool isVerified;

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    DateTime? joinedAt,
    String? phone,
    String? location,
    String? bio,
    String? avatarUrl,
    int? completedJobs,
    double? rating,
    bool? isVerified,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      completedJobs: completedJobs ?? this.completedJobs,
      rating: rating ?? this.rating,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role.name,
        'joinedAt': joinedAt.toIso8601String(),
        'phone': phone,
        'location': location,
        'bio': bio,
        'avatarUrl': avatarUrl,
        'completedJobs': completedJobs,
        'rating': rating,
        'isVerified': isVerified,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'User',
      email: json['email'] as String? ?? '',
      role: UserRole.fromName(json['role'] as String?),
      joinedAt: DateTime.tryParse(json['joinedAt'] as String? ?? '') ?? DateTime.now(),
      phone: json['phone'] as String? ?? '',
      location: json['location'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      completedJobs: (json['completedJobs'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      isVerified: json['isVerified'] as bool? ?? false,
    );
  }
}
