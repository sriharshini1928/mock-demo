import '../models/app_user.dart';

class AuthResult {
  const AuthResult.success(this.user)
      : isSuccess = true,
        errorMessage = null;

  const AuthResult.failure(this.errorMessage)
      : isSuccess = false,
        user = null;

  final bool isSuccess;
  final AppUser? user;
  final String? errorMessage;
}

abstract interface class AuthRepository {
  Future<AppUser?> restoreSession();
  Future<bool> hasSeenOnboarding();
  Future<void> markOnboardingSeen();
  Future<AuthResult> login({required String email, required String password});
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String location = '',
  });
  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  });
  Future<AuthResult> updateProfile({
    required String userId,
    required String name,
    String phone = '',
    String location = '',
    String bio = '',
  });
  Future<void> logout();
}
