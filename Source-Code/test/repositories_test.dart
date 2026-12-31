import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/models/app_user.dart';
import 'package:servixa/models/content_report.dart';
import 'package:servixa/models/service_request.dart';
import 'package:servixa/providers/notification_provider.dart';
import 'package:servixa/providers/request_provider.dart';
import 'package:servixa/repositories/local_service_request_repository.dart';
import 'package:servixa/services/local_storage_backend.dart';
import 'package:servixa/services/local_storage_service.dart';

void main() {
  final now = DateTime(2026, 12, 31, 12, 0);
  final maya = AppUser(
    id: 'u_maya',
    name: 'Maya Rao',
    email: 'maya@servixa.local',
    role: UserRole.member,
    joinedAt: now,
  );
  final arjun = AppUser(
    id: 'u_arjun',
    name: 'Arjun Nair',
    email: 'arjun@servixa.local',
    role: UserRole.provider,
    joinedAt: now,
  );

  test('LocalServiceRequestRepository enforces join/withdraw, follow, history, comments, reports, and notifications', () async {
    final storage = LocalStorageService(backend: MemoryStorageBackend());
    final repo = LocalServiceRequestRepository(storage: storage);
    final reqProvider = RequestProvider(repository: repo);
    final noteProvider = NotificationProvider(repository: repo);

    await reqProvider.loadAll(userId: arjun.id);
    await noteProvider.refresh();
    expect(reqProvider.requests, isNotEmpty);
    final initialNotes = noteProvider.unreadCount;

    // Creator cannot self-join req_101
    final selfJoin = await reqProvider.joinRequest(requestId: 'req_101', actor: maya);
    expect(selfJoin, isFalse);

    // Provider can join, duplicate join blocked, then withdraw cleanly
    final joined = await reqProvider.joinRequest(
      requestId: 'req_101',
      actor: arjun,
      note: 'Bringing wrench kit',
    );
    expect(joined, isTrue);
    expect(reqProvider.hasJoined('req_101', arjun.id), isTrue);

    final dupJoin = await reqProvider.joinRequest(requestId: 'req_101', actor: arjun);
    expect(dupJoin, isFalse);

    final withdrew = await reqProvider.withdrawFromRequest(requestId: 'req_101', actor: arjun);
    expect(withdrew, isTrue);
    expect(reqProvider.hasJoined('req_101', arjun.id), isFalse);

    // Follow / unfollow toggle
    await reqProvider.toggleFollow(requestId: 'req_101', userId: arjun.id);
    expect(reqProvider.isFollowing('req_101'), isTrue);
    await reqProvider.toggleFollow(requestId: 'req_101', userId: arjun.id);
    expect(reqProvider.isFollowing('req_101'), isFalse);

    // Status transition logs history and emits notification
    final started = await reqProvider.transitionStatus(
      requestId: 'req_101',
      nextStatus: RequestStatus.inProgress,
      actor: arjun,
      note: 'Started repair',
    );
    expect(started, isTrue);
    expect(reqProvider.historyFor('req_101').first.toStatus, RequestStatus.inProgress);

    final resolved = await reqProvider.transitionStatus(
      requestId: 'req_101',
      nextStatus: RequestStatus.resolved,
      actor: maya,
    );
    expect(resolved, isTrue);

    // Terminal lock prevents re-opening
    final reopen = await reqProvider.transitionStatus(
      requestId: 'req_101',
      nextStatus: RequestStatus.inProgress,
      actor: arjun,
    );
    expect(reopen, isFalse);

    // Comment & report
    final commented = await reqProvider.addComment(
      requestId: 'req_101',
      actor: maya,
      message: 'Thanks for the quick fix!',
    );
    expect(commented, isTrue);
    expect(reqProvider.commentsFor('req_101').last.message, 'Thanks for the quick fix!');

    final reported = await reqProvider.submitReport(
      targetId: 'req_103',
      targetType: 'request',
      reporter: arjun,
      reason: ReportReason.spam,
      details: 'Test report entry',
    );
    expect(reported, isTrue);

    // Notifications updated and markAllAsRead clears unread count
    await noteProvider.refresh();
    expect(noteProvider.unreadCount, greaterThan(initialNotes));
    await noteProvider.markAllAsRead();
    expect(noteProvider.unreadCount, 0);

    // Repository validation rejects empty comments and invalid report targets
    final badComment = await reqProvider.addComment(
      requestId: 'req_101',
      actor: maya,
      message: '   ',
    );
    expect(badComment, isFalse);

    final badReport = await reqProvider.submitReport(
      targetId: 'req_103',
      targetType: 'invalid_type',
      reporter: arjun,
      reason: ReportReason.spam,
    );
    expect(badReport, isFalse);
  });
}
