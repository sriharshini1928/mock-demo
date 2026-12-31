import 'package:flutter_test/flutter_test.dart';
import 'package:servixa/models/app_user.dart';
import 'package:servixa/models/service_category.dart';
import 'package:servixa/models/service_request.dart';
import 'package:servixa/utils/date_formatter.dart';
import 'package:servixa/utils/status_transition.dart';
import 'package:servixa/utils/validators.dart';

void main() {
  final now = DateTime(2026, 12, 31, 12, 0);

  final creator = AppUser(
    id: 'u_creator',
    name: 'Alice',
    email: 'alice@example.com',
    role: UserRole.member,
    joinedAt: now,
  );
  final provider = AppUser(
    id: 'u_provider',
    name: 'Bob',
    email: 'bob@example.com',
    role: UserRole.provider,
    joinedAt: now,
  );
  final moderator = AppUser(
    id: 'u_mod',
    name: 'Clara',
    email: 'clara@example.com',
    role: UserRole.moderator,
    joinedAt: now,
  );

  ServiceRequest makeRequest({
    RequestStatus status = RequestStatus.open,
    String? assignedToUserId,
    int maxParticipants = 2,
  }) {
    return ServiceRequest(
      id: 'req_1',
      title: 'Fix kitchen sink leak',
      description: 'Pipe underneath sink has a slow drip.',
      category: ServiceCategory.plumbing,
      status: status,
      priority: RequestPriority.high,
      createdByUserId: creator.id,
      assignedToUserId: assignedToUserId,
      location: 'Block B, Apt 204',
      maxParticipants: maxParticipants,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('AppValidators', () {
    test('validates title, description, email, phone, and budget', () {
      expect(AppValidators.title(''), isNotNull);
      expect(AppValidators.title('Hi'), isNotNull);
      expect(AppValidators.title('Fix leaky tap'), isNull);

      expect(AppValidators.description('Too short'), isNotNull);
      expect(AppValidators.description('Detailed issue description here.'), isNull);

      expect(AppValidators.email('bad-email'), isNotNull);
      expect(AppValidators.email('user@servixa.app'), isNull);

      expect(AppValidators.phone(''), isNull);
      expect(AppValidators.phone('abc'), isNotNull);
      expect(AppValidators.phone('+91 9876543210'), isNull);

      expect(AppValidators.budget('-5'), isNotNull);
      expect(AppValidators.budget('250.50'), isNull);
    });
  });

  group('DateFormatter', () {
    test('formats absolute and relative timestamps cleanly', () {
      expect(DateFormatter.formatDate(DateTime(2026, 12, 31)), '31 Dec 2026');
      expect(DateFormatter.formatTime(DateTime(2026, 12, 31, 14, 5)), '2:05 PM');
      expect(
        DateFormatter.formatRelative(now.subtract(const Duration(minutes: 15)), now: now),
        '15m ago',
      );
      expect(
        DateFormatter.formatRelative(now.subtract(const Duration(days: 1)), now: now),
        'Yesterday',
      );
      expect(
        DateFormatter.formatRelative(now.add(const Duration(hours: 3)), now: now),
        'In 3h',
      );
    });
  });

  group('StatusTransition', () {
    test('allows open -> inProgress -> resolved for valid roles', () {
      final openReq = makeRequest();
      expect(
        StatusTransition.evaluate(
          request: openReq,
          nextStatus: RequestStatus.inProgress,
          actor: provider,
        ).isAllowed,
        isTrue,
      );

      final inProgressReq = makeRequest(
        status: RequestStatus.inProgress,
        assignedToUserId: provider.id,
      );
      expect(
        StatusTransition.evaluate(
          request: inProgressReq,
          nextStatus: RequestStatus.resolved,
          actor: provider,
        ).isAllowed,
        isTrue,
      );
    });

    test('blocks skipping open directly to resolved', () {
      final openReq = makeRequest();
      final result = StatusTransition.evaluate(
        request: openReq,
        nextStatus: RequestStatus.resolved,
        actor: moderator,
      );
      expect(result.isAllowed, isFalse);
    });

    test('enforces role permissions for starting and cancelling', () {
      final openReq = makeRequest();
      expect(
        StatusTransition.evaluate(
          request: openReq,
          nextStatus: RequestStatus.inProgress,
          actor: creator,
        ).isAllowed,
        isFalse,
      );
      expect(
        StatusTransition.evaluate(
          request: openReq,
          nextStatus: RequestStatus.cancelled,
          actor: provider,
        ).isAllowed,
        isFalse,
      );
      expect(
        StatusTransition.evaluate(
          request: openReq,
          nextStatus: RequestStatus.cancelled,
          actor: creator,
        ).isAllowed,
        isTrue,
      );
    });

    test('locks terminal states permanently', () {
      for (final terminal in [
        RequestStatus.resolved,
        RequestStatus.completed,
        RequestStatus.cancelled,
      ]) {
        final req = makeRequest(status: terminal);
        final decision = StatusTransition.evaluate(
          request: req,
          nextStatus: RequestStatus.inProgress,
          actor: moderator,
        );
        expect(StatusTransition.isTerminal(terminal), isTrue);
        expect(decision.isAllowed, isFalse);
      }
    });

    test('blocks self-join by creators, duplicates, full requests, and terminal states', () {
      final openReq = makeRequest(maxParticipants: 1);
      expect(
        StatusTransition.evaluateJoin(
          request: openReq,
          actor: creator,
          activeParticipantCount: 0,
        ).isAllowed,
        isFalse,
      );
      expect(
        StatusTransition.evaluateJoin(
          request: openReq,
          actor: provider,
          activeParticipantCount: 0,
          alreadyJoined: true,
        ).isAllowed,
        isFalse,
      );
      expect(
        StatusTransition.evaluateJoin(
          request: openReq,
          actor: provider,
          activeParticipantCount: 1,
        ).isAllowed,
        isFalse,
      );
      expect(
        StatusTransition.evaluateJoin(
          request: makeRequest(status: RequestStatus.cancelled),
          actor: provider,
          activeParticipantCount: 0,
        ).isAllowed,
        isFalse,
      );
      expect(
        StatusTransition.evaluateJoin(
          request: openReq,
          actor: provider,
          activeParticipantCount: 0,
        ).isAllowed,
        isTrue,
      );
    });
  });
}
