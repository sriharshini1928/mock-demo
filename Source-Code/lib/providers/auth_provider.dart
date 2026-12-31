import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/local_auth_repository.dart';

/// Reactive authentication and onboarding session state controller.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? LocalAuthRepository();

  final AuthRepository _repository;

  bool _isInitialized = false;
  bool _isBusy = false;
  bool _hasSeenOnboarding = false;
  AppUser? _currentUser;
  String? _errorMessage;

  bool get isInitialized => _isInitialized;
  bool get isBusy => _isBusy;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    _isBusy = true;
    notifyListeners();
    _hasSeenOnboarding = await _repository.hasSeenOnboarding();
    _currentUser = await _repository.restoreSession();
    _isInitialized = true;
    _isBusy = false;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    await _repository.markOnboardingSeen();
    _hasSeenOnboarding = true;
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    _setBusy(true);
    final result = await _repository.login(email: email, password: password);
    if (result.isSuccess) {
      _currentUser = result.user;
      _errorMessage = null;
    } else {
      _errorMessage = result.errorMessage;
    }
    _setBusy(false);
    return result.isSuccess;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = '',
    String location = '',
  }) async {
    _setBusy(true);
    final result = await _repository.register(
      name: name,
      email: email,
      password: password,
      role: role,
      phone: phone,
      location: location,
    );
    if (result.isSuccess) {
      _currentUser = result.user;
      _errorMessage = null;
    } else {
      _errorMessage = result.errorMessage;
    }
    _setBusy(false);
    return result.isSuccess;
  }

  Future<bool> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    _setBusy(true);
    final result = await _repository.resetPassword(
      email: email,
      newPassword: newPassword,
    );
    _errorMessage = result.isSuccess ? null : result.errorMessage;
    _setBusy(false);
    return result.isSuccess;
  }

  Future<bool> updateProfile({
    required String name,
    String phone = '',
    String location = '',
    String bio = '',
  }) async {
    final user = _currentUser;
    if (user == null) {
      _errorMessage = 'You must be signed in to update your profile.';
      notifyListeners();
      return false;
    }
    _setBusy(true);
    final result = await _repository.updateProfile(
      userId: user.id,
      name: name,
      phone: phone,
      location: location,
      bio: bio,
    );
    if (result.isSuccess) {
      _currentUser = result.user;
      _errorMessage = null;
    } else {
      _errorMessage = result.errorMessage;
    }
    _setBusy(false);
    return result.isSuccess;
  }

  Future<void> logout() async {
    await _repository.logout();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
