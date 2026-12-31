import 'dart:convert';

import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/content_report.dart';
import '../models/participation.dart';
import '../models/request_comment.dart';
import '../models/service_request.dart';
import '../models/status_history_entry.dart';
import '../services/local_storage_backend.dart';
import '../services/local_storage_service.dart';
import '../services/seed_data_service.dart';
import '../utils/status_transition.dart';
import '../utils/validators.dart';
import 'service_request_repository.dart';

/// Offline-first repository using LocalStorageService's serialized transaction queue
/// so join/withdraw, follow/unfollow, status history, comments, reports, and
/// notifications stay atomically consistent.
class LocalServiceRequestRepository implements ServiceRequestRepository {
  LocalServiceRequestRepository({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  static const String requestsKey = 'servixa_requests_v1';
  static const String participationsKey = 'servixa_participations_v1';
  static const String commentsKey = 'servixa_comments_v1';
  static const String historyKey = 'servixa_status_history_v1';
  static const String notificationsKey = 'servixa_notifications_v1';
  static const String reportsKey = 'servixa_reports_v1';
  static const String followsKey = 'servixa_follows_v1';

  final LocalStorageService _storage;

  Future<void> _ensureSeededTx(LocalStorageBackend b) async {
    final existing = await b.getString(requestsKey);
    if (existing != null && existing.isNotEmpty) return;

    final bundle = SeedDataService.createInitialBundle();
    await b.setString(requestsKey, jsonEncode(bundle.requests.map((e) => e.toJson()).toList()));
    await b.setString(
      participationsKey,
      jsonEncode(bundle.participations.map((e) => e.toJson()).toList()),
    );
    await b.setString(commentsKey, jsonEncode(bundle.comments.map((e) => e.toJson()).toList()));
    await b.setString(historyKey, jsonEncode(bundle.statusHistory.map((e) => e.toJson()).toList()));
    await b.setString(
      notificationsKey,
      jsonEncode(bundle.notifications.map((e) => e.toJson()).toList()),
    );
    await b.setString(reportsKey, jsonEncode(bundle.reports.map((e) => e.toJson()).toList()));
    await b.setString(followsKey, jsonEncode(<String, List<String>>{}));
  }

  Future<List<Map<String, dynamic>>> _readListTx(LocalStorageBackend b, String key) async {
    final raw = await b.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return <Map<String, dynamic>>[];
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  Future<Map<String, List<String>>> _readFollowsTx(LocalStorageBackend b) async {
    final raw = await b.getString(followsKey);
    if (raw == null || raw.isEmpty) return <String, List<String>>{};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, (value as List<dynamic>).whereType<String>().toList()),
      );
    } catch (_) {
      return <String, List<String>>{};
    }
  }

  Future<void> _pushNotificationTx(LocalStorageBackend b, AppNotification note) async {
    final rows = await _readListTx(b, notificationsKey);
    rows.insert(0, note.toJson());
    await b.setString(notificationsKey, jsonEncode(rows));
  }

  Future<void> _pushHistoryTx(LocalStorageBackend b, StatusHistoryEntry entry) async {
    final rows = await _readListTx(b, historyKey);
    rows.insert(0, entry.toJson());
    await b.setString(historyKey, jsonEncode(rows));
  }

  String _nextId(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch}';

  @override
  Future<ServixaSnapshot> loadSnapshot({required String userId}) {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      final requests = (await _readListTx(b, requestsKey)).map(ServiceRequest.fromJson).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      final participations =
          (await _readListTx(b, participationsKey)).map(Participation.fromJson).toList();
      final comments = (await _readListTx(b, commentsKey)).map(RequestComment.fromJson).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final statusHistory =
          (await _readListTx(b, historyKey)).map(StatusHistoryEntry.fromJson).toList()
            ..sort((a, b) => b.changedAt.compareTo(a.changedAt));
      final notifications =
          (await _readListTx(b, notificationsKey)).map(AppNotification.fromJson).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final reports = (await _readListTx(b, reportsKey)).map(ContentReport.fromJson).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final followsMap = await _readFollowsTx(b);

      return ServixaSnapshot(
        requests: requests,
        participations: participations,
        comments: comments,
        statusHistory: statusHistory,
        notifications: notifications,
        reports: reports,
        followedRequestIds: (followsMap[userId] ?? const <String>[]).toSet(),
      );
    });
  }

  String? _validateRequest(ServiceRequest request) {
    final titleErr = AppValidators.title(request.title);
    if (titleErr != null) return titleErr;
    final descErr = AppValidators.description(request.description);
    if (descErr != null) return descErr;
    final locErr = AppValidators.location(request.location);
    if (locErr != null) return locErr;
    if (request.estimatedBudget < 0) return 'Budget cannot be negative.';
    if (request.maxParticipants < 1 || request.maxParticipants > 100) {
      return 'Participants must be between 1 and 100.';
    }
    return null;
  }

  @override
  Future<RepoResult<ServiceRequest>> createRequest({
    required ServiceRequest request,
    required AppUser actor,
  }) {
    return _storage.runInTransaction((b) async {
      final validationError = _validateRequest(request);
      if (validationError != null) return RepoResult.failure(validationError);
      if (request.createdByUserId != actor.id) {
        return const RepoResult.failure('Request creator must match the signed-in user.');
      }
      if (request.status != RequestStatus.open) {
        return const RepoResult.failure('New requests must start in Open status.');
      }

      await _ensureSeededTx(b);
      final rows = await _readListTx(b, requestsKey);
      rows.insert(0, request.toJson());
      await b.setString(requestsKey, jsonEncode(rows));

      await _pushHistoryTx(
        b,
        StatusHistoryEntry(
          id: _nextId('hist'),
          requestId: request.id,
          fromStatus: null,
          toStatus: request.status,
          changedByUserId: actor.id,
          changedByName: actor.name,
          changedAt: DateTime.now(),
          note: 'Request created',
        ),
      );
      await _pushNotificationTx(
        b,
        AppNotification(
          id: _nextId('not'),
          title: 'Request created',
          body: '"${request.title}" is now ${request.status.label}.',
          type: NotificationType.statusUpdate,
          relatedRequestId: request.id,
          createdAt: DateTime.now(),
        ),
      );
      return RepoResult.success(request);
    });
  }

  @override
  Future<RepoResult<ServiceRequest>> updateRequest({
    required ServiceRequest request,
    required AppUser actor,
  }) {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      final requests = (await _readListTx(b, requestsKey)).map(ServiceRequest.fromJson).toList();
      final idx = requests.indexWhere((r) => r.id == request.id);
      if (idx < 0) return const RepoResult.failure('Request not found.');

      final validationError = _validateRequest(request);
      if (validationError != null) return RepoResult.failure(validationError);

      final current = requests[idx];
      if (StatusTransition.isTerminal(current.status)) {
        return RepoResult.failure('Cannot edit a ${current.status.label} request.');
      }
      if (current.createdByUserId != actor.id && actor.role != UserRole.moderator) {
        return const RepoResult.failure('Only the request creator or a moderator can edit.');
      }

      final updated = request.copyWith(updatedAt: DateTime.now());
      requests[idx] = updated;
      await b.setString(requestsKey, jsonEncode(requests.map((r) => r.toJson()).toList()));
      return RepoResult.success(updated);
    });
  }

  @override
  Future<RepoResult<ServiceRequest>> transitionStatus({
    required String requestId,
    required RequestStatus nextStatus,
    required AppUser actor,
    String note = '',
  }) {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      final requests = (await _readListTx(b, requestsKey)).map(ServiceRequest.fromJson).toList();
      final idx = requests.indexWhere((r) => r.id == requestId);
      if (idx < 0) return const RepoResult.failure('Request not found.');

      final current = requests[idx];
      final decision = StatusTransition.evaluate(
        request: current,
        nextStatus: nextStatus,
        actor: actor,
      );
      if (!decision.isAllowed) {
        return RepoResult.failure(decision.reason ?? 'Transition not allowed.');
      }

      final now = DateTime.now();
      final updated = current.copyWith(
        status: nextStatus,
        assignedToUserId:
            nextStatus == RequestStatus.inProgress ? (current.assignedToUserId ?? actor.id) : null,
        updatedAt: now,
      );
      requests[idx] = updated;
      await b.setString(requestsKey, jsonEncode(requests.map((r) => r.toJson()).toList()));

      await _pushHistoryTx(
        b,
        StatusHistoryEntry(
          id: _nextId('hist'),
          requestId: requestId,
          fromStatus: current.status,
          toStatus: nextStatus,
          changedByUserId: actor.id,
          changedByName: actor.name,
          changedAt: now,
          note: note.trim().isEmpty ? 'Moved to ${nextStatus.label}' : note.trim(),
        ),
      );
      await _pushNotificationTx(
        b,
        AppNotification(
          id: _nextId('not'),
          title: 'Status: ${nextStatus.label}',
          body: '${actor.name} updated "${current.title}" to ${nextStatus.label}.',
          type: NotificationType.statusUpdate,
          relatedRequestId: requestId,
          createdAt: now,
        ),
      );
      return RepoResult.success(updated);
    });
  }

  @override
  Future<RepoResult<Participation>> joinRequest({
    required String requestId,
    required AppUser actor,
    String note = '',
  }) {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      final requests = (await _readListTx(b, requestsKey)).map(ServiceRequest.fromJson).toList();
      ServiceRequest? target;
      for (final r in requests) {
        if (r.id == requestId) {
          target = r;
          break;
        }
      }
      if (target == null) return const RepoResult.failure('Request not found.');

      final participations =
          (await _readListTx(b, participationsKey)).map(Participation.fromJson).toList();
      final activeForReq = participations.where(
        (p) =>
            p.requestId == requestId &&
            p.status != ParticipationStatus.withdrawn &&
            p.status != ParticipationStatus.declined,
      );
      final alreadyJoined = activeForReq.any((p) => p.userId == actor.id);

      final decision = StatusTransition.evaluateJoin(
        request: target,
        actor: actor,
        activeParticipantCount: activeForReq.length,
        alreadyJoined: alreadyJoined,
      );
      if (!decision.isAllowed) {
        return RepoResult.failure(decision.reason ?? 'Cannot join request.');
      }

      final now = DateTime.now();
      final entry = Participation(
        id: _nextId('part'),
        requestId: requestId,
        userId: actor.id,
        userName: actor.name,
        status: ParticipationStatus.accepted,
        joinedAt: now,
        note: note.trim(),
      );
      participations.add(entry);
      await b.setString(
        participationsKey,
        jsonEncode(participations.map((p) => p.toJson()).toList()),
      );

      await _pushNotificationTx(
        b,
        AppNotification(
          id: _nextId('not'),
          title: 'New participant joined',
          body: '${actor.name} joined "${target.title}".',
          type: NotificationType.participation,
          relatedRequestId: requestId,
          createdAt: now,
        ),
      );
      return RepoResult.success(entry);
    });
  }

  @override
  Future<RepoResult<void>> withdrawFromRequest({
    required String requestId,
    required AppUser actor,
  }) {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      final participations =
          (await _readListTx(b, participationsKey)).map(Participation.fromJson).toList();
      final idx = participations.indexWhere(
        (p) =>
            p.requestId == requestId &&
            p.userId == actor.id &&
            p.status != ParticipationStatus.withdrawn,
      );
      if (idx < 0) {
        return const RepoResult.failure('No active participation found to withdraw.');
      }

      participations[idx] = participations[idx].copyWith(status: ParticipationStatus.withdrawn);
      await b.setString(
        participationsKey,
        jsonEncode(participations.map((p) => p.toJson()).toList()),
      );

      await _pushNotificationTx(
        b,
        AppNotification(
          id: _nextId('not'),
          title: 'Participant withdrew',
          body: '${actor.name} withdrew from request $requestId.',
          type: NotificationType.participation,
          relatedRequestId: requestId,
          createdAt: DateTime.now(),
        ),
      );
      return const RepoResult.success(null);
    });
  }

  @override
  Future<RepoResult<bool>> toggleFollow({
    required String requestId,
    required String userId,
  }) {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      final follows = await _readFollowsTx(b);
      final list = (follows[userId] ?? <String>[]).toSet();
      final isNowFollowing = list.add(requestId);
      if (!isNowFollowing) {
        list.remove(requestId);
      }
      follows[userId] = list.toList();
      await b.setString(followsKey, jsonEncode(follows));
      return RepoResult.success(isNowFollowing);
    });
  }

  @override
  Future<RepoResult<RequestComment>> addComment({
    required String requestId,
    required AppUser actor,
    required String message,
  }) {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      final trimmed = message.trim();
      final commentError = AppValidators.comment(trimmed);
      if (commentError != null) {
        return RepoResult.failure(commentError);
      }

      final now = DateTime.now();
      final comment = RequestComment(
        id: _nextId('cmt'),
        requestId: requestId,
        authorId: actor.id,
        authorName: actor.name,
        message: trimmed,
        createdAt: now,
      );
      final comments = await _readListTx(b, commentsKey);
      comments.add(comment.toJson());
      await b.setString(commentsKey, jsonEncode(comments));

      await _pushNotificationTx(
        b,
        AppNotification(
          id: _nextId('not'),
          title: 'New comment',
          body: '${actor.name}: $trimmed',
          type: NotificationType.newComment,
          relatedRequestId: requestId,
          createdAt: now,
        ),
      );
      return RepoResult.success(comment);
    });
  }

  @override
  Future<RepoResult<ContentReport>> submitReport({
    required String targetId,
    required String targetType,
    required AppUser reporter,
    required ReportReason reason,
    String details = '',
  }) {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      if (targetId.trim().isEmpty) {
        return const RepoResult.failure('Report target ID is required.');
      }
      if (targetType != 'request' && targetType != 'comment' && targetType != 'user') {
        return const RepoResult.failure('Invalid report target type.');
      }
      if (details.trim().length > 500) {
        return const RepoResult.failure('Report details must be 500 characters or fewer.');
      }
      final now = DateTime.now();
      final report = ContentReport(
        id: _nextId('rep'),
        targetId: targetId,
        targetType: targetType,
        reporterUserId: reporter.id,
        reason: reason,
        status: ReportStatus.submitted,
        createdAt: now,
        details: details.trim(),
      );
      final reports = await _readListTx(b, reportsKey);
      reports.insert(0, report.toJson());
      await b.setString(reportsKey, jsonEncode(reports));

      await _pushNotificationTx(
        b,
        AppNotification(
          id: _nextId('not'),
          title: 'Report submitted',
          body: 'Reported $targetType ($targetId) for ${reason.label}.',
          type: NotificationType.system,
          relatedRequestId: targetType == 'request' ? targetId : null,
          createdAt: now,
        ),
      );
      return RepoResult.success(report);
    });
  }

  @override
  Future<List<AppNotification>> loadNotifications() {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      return (await _readListTx(b, notificationsKey)).map(AppNotification.fromJson).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  @override
  Future<void> markNotificationRead(String notificationId) {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      final list = (await _readListTx(b, notificationsKey)).map(AppNotification.fromJson).toList();
      final updated = list
          .map((n) => n.id == notificationId ? n.copyWith(isRead: true) : n)
          .toList();
      await b.setString(notificationsKey, jsonEncode(updated.map((n) => n.toJson()).toList()));
    });
  }

  @override
  Future<void> markAllNotificationsRead() {
    return _storage.runInTransaction((b) async {
      await _ensureSeededTx(b);
      final list = (await _readListTx(b, notificationsKey)).map(AppNotification.fromJson).toList();
      final updated = list.map((n) => n.copyWith(isRead: true)).toList();
      await b.setString(notificationsKey, jsonEncode(updated.map((n) => n.toJson()).toList()));
    });
  }
}
