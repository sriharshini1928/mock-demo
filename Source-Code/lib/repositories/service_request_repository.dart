import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/content_report.dart';
import '../models/participation.dart';
import '../models/request_comment.dart';
import '../models/service_request.dart';
import '../models/status_history_entry.dart';

class RepoResult<T> {
  const RepoResult.success(this.data)
      : isSuccess = true,
        errorMessage = null;

  const RepoResult.failure(this.errorMessage)
      : isSuccess = false,
        data = null;

  final bool isSuccess;
  final T? data;
  final String? errorMessage;
}

class ServixaSnapshot {
  const ServixaSnapshot({
    required this.requests,
    required this.participations,
    required this.comments,
    required this.statusHistory,
    required this.notifications,
    required this.reports,
    required this.followedRequestIds,
  });

  final List<ServiceRequest> requests;
  final List<Participation> participations;
  final List<RequestComment> comments;
  final List<StatusHistoryEntry> statusHistory;
  final List<AppNotification> notifications;
  final List<ContentReport> reports;
  final Set<String> followedRequestIds;
}

abstract interface class ServiceRequestRepository {
  Future<ServixaSnapshot> loadSnapshot({required String userId});

  Future<RepoResult<ServiceRequest>> createRequest({
    required ServiceRequest request,
    required AppUser actor,
  });

  Future<RepoResult<ServiceRequest>> updateRequest({
    required ServiceRequest request,
    required AppUser actor,
  });

  Future<RepoResult<ServiceRequest>> transitionStatus({
    required String requestId,
    required RequestStatus nextStatus,
    required AppUser actor,
    String note = '',
  });

  Future<RepoResult<Participation>> joinRequest({
    required String requestId,
    required AppUser actor,
    String note = '',
  });

  Future<RepoResult<void>> withdrawFromRequest({
    required String requestId,
    required AppUser actor,
  });

  Future<RepoResult<bool>> toggleFollow({
    required String requestId,
    required String userId,
  });

  Future<RepoResult<RequestComment>> addComment({
    required String requestId,
    required AppUser actor,
    required String message,
  });

  Future<RepoResult<ContentReport>> submitReport({
    required String targetId,
    required String targetType,
    required AppUser reporter,
    required ReportReason reason,
    String details = '',
  });

  Future<List<AppNotification>> loadNotifications();
  Future<void> markNotificationRead(String notificationId);
  Future<void> markAllNotificationsRead();
}
