import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/models/service_category.dart';
import 'package:servixa/models/service_request.dart';
import 'package:servixa/providers/auth_provider.dart';
import 'package:servixa/providers/notification_provider.dart';
import 'package:servixa/providers/request_provider.dart';
import 'package:servixa/repositories/local_auth_repository.dart';
import 'package:servixa/repositories/local_service_request_repository.dart';
import 'package:servixa/services/local_storage_backend.dart';
import 'package:servixa/services/local_storage_service.dart';
import 'package:servixa/services/seed_data_service.dart';

void main() {
  test('Session and created service request persist across full provider reload', () async {
    // Shared key-value backend simulating browser localStorage surviving a page reload.
    final sharedBackend = MemoryStorageBackend();

    // --- Session 1: onboard, sign in, create a request ---
    final storage1 = LocalStorageService(backend: sharedBackend);
    final auth1 = AuthProvider(repository: LocalAuthRepository(storage: storage1));
    final req1 = RequestProvider(repository: LocalServiceRequestRepository(storage: storage1));

    await auth1.initialize();
    await auth1.completeOnboarding();
    final loggedIn = await auth1.login(
      email: 'maya@servixa.local',
      password: SeedDataService.demoPassword,
    );
    expect(loggedIn, isTrue);

    final actor = auth1.currentUser!;
    await req1.loadAll(userId: actor.id);

    final now = DateTime.now();
    final newReq = ServiceRequest(
      id: 'req_persist_1',
      title: 'Web Persistence Test Pipe',
      description: 'Testing that localStorage keeps this request after browser reload.',
      category: ServiceCategory.plumbing,
      status: RequestStatus.open,
      priority: RequestPriority.high,
      createdByUserId: actor.id,
      location: 'Block A, Indiranagar',
      estimatedBudget: 50,
      maxParticipants: 2,
      tags: const ['persistence', 'web'],
      createdAt: now,
      updatedAt: now,
    );

    final created = await req1.createRequest(request: newReq, actor: actor);
    expect(created, isTrue);

    // --- Simulate browser reload: brand-new storage wrapper + providers ---
    final storage2 = LocalStorageService(backend: sharedBackend);
    final auth2 = AuthProvider(repository: LocalAuthRepository(storage: storage2));
    final reqRepo2 = LocalServiceRequestRepository(storage: storage2);
    final req2 = RequestProvider(repository: reqRepo2);
    final note2 = NotificationProvider(repository: reqRepo2);

    await auth2.initialize();
    expect(auth2.hasSeenOnboarding, isTrue);
    expect(auth2.isAuthenticated, isTrue);
    expect(auth2.currentUser?.email, 'maya@servixa.local');

    await req2.loadAll(userId: auth2.currentUser!.id);
    await note2.refresh();

    expect(
      req2.requests.any((r) => r.id == 'req_persist_1' && r.title == 'Web Persistence Test Pipe'),
      isTrue,
    );
    expect(
      note2.notifications.any((n) => n.relatedRequestId == 'req_persist_1'),
      isTrue,
    );
  });
}
