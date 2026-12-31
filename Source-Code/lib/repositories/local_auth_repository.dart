import '../models/app_user.dart';
import '../services/local_storage_service.dart';
import '../services/password_hasher.dart';
import '../services/seed_data_service.dart';
import 'auth_repository.dart';

/// Offline-first AuthRepository backed by LocalStorageService and salted SHA-256 hashes.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  static const String usersKey = 'servixa_users_v1';
  static const String passwordHashesKey = 'servixa_password_hashes_v1';
  static const String sessionUserIdKey = 'servixa_session_user_id_v1';
  static const String onboardingSeenKey = 'servixa_onboarding_seen_v1';

  final LocalStorageService _storage;
  bool _seeded = false;

  Future<void> _ensureSeeded() async {
    if (_seeded) return;
    final existing = await _storage.readJsonList(usersKey);
    if (existing.isEmpty) {
      final bundle = SeedDataService.createInitialBundle();
      await _storage.writeJsonList(
        usersKey,
        bundle.users.map((u) => u.toJson()).toList(),
      );
      await _storage.writeJsonMap(
        passwordHashesKey,
        bundle.passwordHashesByUserId,
      );
    }
    _seeded = true;
  }

  Future<List<AppUser>> _readUsers() async {
    await _ensureSeeded();
    final rows = await _storage.readJsonList(usersKey);
    return rows.map(AppUser.fromJson).toList();
  }

  Future<Map<String, String>> _readHashes() async {
    await _ensureSeeded();
    final map = await _storage.readJsonMap(passwordHashesKey);
    if (map == null) return <String, String>{};
    return map.map((key, value) => MapEntry(key, value.toString()));
  }

  @override
  Future<AppUser?> restoreSession() async {
    final userId = await _storage.readString(sessionUserIdKey);
    if (userId == null || userId.isEmpty) return null;
    final users = await _readUsers();
    for (final user in users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  @override
  Future<bool> hasSeenOnboarding() async {
    final raw = await _storage.readString(onboardingSeenKey);
    return raw == 'true';
  }

  @override
  Future<void> markOnboardingSeen() async {
    await _storage.writeString(onboardingSeenKey, 'true');
  }

  @override
  Future<AuthResult> login({required String email, required String password}) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _readUsers();
    AppUser? match;
    for (final user in users) {
      if (user.email.trim().toLowerCase() == normalizedEmail) {
        match = user;
        break;
      }
    }
    if (match == null) {
      return const AuthResult.failure('No account found for that email address.');
    }

    final hashes = await _readHashes();
    final storedHash = hashes[match.id];
    if (storedHash == null || !PasswordHasher.verify(password, storedHash)) {
      return const AuthResult.failure('Incorrect password. Please try again.');
    }

    await _storage.writeString(sessionUserIdKey, match.id);
    return AuthResult.success(match);
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String location = '',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _readUsers();
    if (users.any((u) => u.email.trim().toLowerCase() == normalizedEmail)) {
      return const AuthResult.failure('An account with that email already exists.');
    }

    final hashes = await _readHashes();
    final newUser = AppUser(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      role: role,
      phone: phone.trim(),
      location: location.trim(),
      joinedAt: DateTime.now(),
    );

    users.add(newUser);
    hashes[newUser.id] = PasswordHasher.hash(password);

    await _storage.writeJsonList(usersKey, users.map((u) => u.toJson()).toList());
    await _storage.writeJsonMap(passwordHashesKey, hashes);
    await _storage.writeString(sessionUserIdKey, newUser.id);
    return AuthResult.success(newUser);
  }

  @override
  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _readUsers();
    AppUser? match;
    for (final user in users) {
      if (user.email.trim().toLowerCase() == normalizedEmail) {
        match = user;
        break;
      }
    }
    if (match == null) {
      return const AuthResult.failure('No account matches that email address.');
    }

    final hashes = await _readHashes();
    hashes[match.id] = PasswordHasher.hash(newPassword);
    await _storage.writeJsonMap(passwordHashesKey, hashes);
    return AuthResult.success(match);
  }

  @override
  Future<AuthResult> updateProfile({
    required String userId,
    required String name,
    String phone = '',
    String location = '',
    String bio = '',
  }) async {
    final users = await _readUsers();
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx < 0) {
      return const AuthResult.failure('Account not found.');
    }
    final updated = users[idx].copyWith(
      name: name.trim(),
      phone: phone.trim(),
      location: location.trim(),
      bio: bio.trim(),
    );
    users[idx] = updated;
    await _storage.writeJsonList(usersKey, users.map((u) => u.toJson()).toList());
    return AuthResult.success(updated);
  }

  @override
  Future<void> logout() async {
    await _storage.remove(sessionUserIdKey);
  }
}
