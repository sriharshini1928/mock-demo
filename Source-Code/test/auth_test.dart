import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/models/app_user.dart';
import 'package:servixa/providers/auth_provider.dart';
import 'package:servixa/repositories/local_auth_repository.dart';
import 'package:servixa/services/local_storage_backend.dart';
import 'package:servixa/services/local_storage_service.dart';
import 'package:servixa/services/seed_data_service.dart';

void main() {
  test('LocalAuthRepository persists session, registers, resets password, and logs out', () async {
    final storage = LocalStorageService(backend: MemoryStorageBackend());
    final repo = LocalAuthRepository(storage: storage);
    final auth = AuthProvider(repository: repo);

    await auth.initialize();
    expect(auth.hasSeenOnboarding, isFalse);
    await auth.completeOnboarding();
    expect(auth.hasSeenOnboarding, isTrue);

    // Seeded login works
    final seededOk = await auth.login(
      email: 'maya@servixa.local',
      password: SeedDataService.demoPassword,
    );
    expect(seededOk, isTrue);
    expect(auth.currentUser?.name, 'Maya Rao');

    // Session restores across new provider instance
    final restored = AuthProvider(repository: LocalAuthRepository(storage: storage));
    await restored.initialize();
    expect(restored.isAuthenticated, isTrue);
    expect(restored.currentUser?.email, 'maya@servixa.local');

    // Register new account
    final regOk = await auth.register(
      name: 'Dev User',
      email: 'dev@servixa.local',
      password: 'NewPassword1!',
      role: UserRole.provider,
    );
    expect(regOk, isTrue);
    expect(auth.currentUser?.role, UserRole.provider);

    // Password reset
    final resetOk = await auth.resetPassword(
      email: 'dev@servixa.local',
      newPassword: 'UpdatedPassword2!',
    );
    expect(resetOk, isTrue);
    await auth.logout();
    expect(auth.isAuthenticated, isFalse);

    final reloginOk = await auth.login(
      email: 'dev@servixa.local',
      password: 'UpdatedPassword2!',
    );
    expect(reloginOk, isTrue);
  });
}
