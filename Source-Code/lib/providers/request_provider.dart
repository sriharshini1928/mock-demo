import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../models/content_report.dart';
import '../models/participation.dart';
import '../models/request_comment.dart';
import '../models/service_request.dart';
import '../models/status_history_entry.dart';
import '../repositories/local_service_request_repository.dart';
import '../repositories/service_request_repository.dart';

/// Reactive state controller for Servixa service requests, joins, comments, history, and reports.
class RequestProvider extends ChangeNotifier {
  RequestProvider({ServiceRequestRepository? repository})
      : _repository = repository ?? LocalServiceRequestRepository();

  final ServiceRequestRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;
  List<ServiceRequest> _requests = [];
  List<Participation> _participations = [];
  List<RequestComment> _comments = [];
  List<StatusHistoryEntry> _statusHistory = [];
  List<ContentReport> _reports = [];
  Set<String> _followedRequestIds = {};

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ServiceRequest> get requests => List.unmodifiable(_requests);
  List<Participation> get participations => List.unmodifiable(_participations);
  List<RequestComment> get comments => List.unmodifiable(_comments);
  List<StatusHistoryEntry> get statusHistory => List.unmodifiable(_statusHistory);
  List<ContentReport> get reports => List.unmodifiable(_reports);
  Set<String> get followedRequestIds => Set.unmodifiable(_followedRequestIds);

  List<Participation> activeParticipantsFor(String requestId) {
    return _participations
        .where(
          (p) =>
              p.requestId == requestId &&
              p.status != ParticipationStatus.withdrawn &&
              p.status != ParticipationStatus.declined,
        )
        .toList();
  }

  List<RequestComment> commentsFor(String requestId) {
    return _comments.where((c) => c.requestId == requestId).toList();
  }

  List<StatusHistoryEntry> historyFor(String requestId) {
    return _statusHistory.where((h) => h.requestId == requestId).toList();
  }

  bool isFollowing(String requestId) => _followedRequestIds.contains(requestId);

  bool hasJoined(String requestId, String userId) {
    return activeParticipantsFor(requestId).any((p) => p.userId == userId);
  }

  Future<void> loadAll({required String userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final snapshot = await _repository.loadSnapshot(userId: userId);
    _applySnapshot(snapshot);
    _isLoading = false;
    notifyListeners();
  }

  void _applySnapshot(ServixaSnapshot s) {
    _requests = s.requests;
    _participations = s.participations;
    _comments = s.comments;
    _statusHistory = s.statusHistory;
    _reports = s.reports;
    _followedRequestIds = s.followedRequestIds;
  }

  Future<bool> createRequest({required ServiceRequest request, required AppUser actor}) async {
    final result = await _repository.createRequest(request: request, actor: actor);
    if (!result.isSuccess) {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
    await loadAll(userId: actor.id);
    return true;
  }

  Future<bool> updateRequest({required ServiceRequest request, required AppUser actor}) async {
    final result = await _repository.updateRequest(request: request, actor: actor);
    if (!result.isSuccess) {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
    await loadAll(userId: actor.id);
    return true;
  }

  Future<bool> transitionStatus({
    required String requestId,
    required RequestStatus nextStatus,
    required AppUser actor,
    String note = '',
  }) async {
    final result = await _repository.transitionStatus(
      requestId: requestId,
      nextStatus: nextStatus,
      actor: actor,
      note: note,
    );
    if (!result.isSuccess) {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
    await loadAll(userId: actor.id);
    return true;
  }

  Future<bool> joinRequest({
    required String requestId,
    required AppUser actor,
    String note = '',
  }) async {
    final result = await _repository.joinRequest(
      requestId: requestId,
      actor: actor,
      note: note,
    );
    if (!result.isSuccess) {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
    await loadAll(userId: actor.id);
    return true;
  }

  Future<bool> withdrawFromRequest({
    required String requestId,
    required AppUser actor,
  }) async {
    final result = await _repository.withdrawFromRequest(
      requestId: requestId,
      actor: actor,
    );
    if (!result.isSuccess) {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
    await loadAll(userId: actor.id);
    return true;
  }

  Future<bool> toggleFollow({required String requestId, required String userId}) async {
    final result = await _repository.toggleFollow(requestId: requestId, userId: userId);
    if (!result.isSuccess) {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
    await loadAll(userId: userId);
    return true;
  }

  Future<bool> addComment({
    required String requestId,
    required AppUser actor,
    required String message,
  }) async {
    final result = await _repository.addComment(
      requestId: requestId,
      actor: actor,
      message: message,
    );
    if (!result.isSuccess) {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
    await loadAll(userId: actor.id);
    return true;
  }

  Future<bool> submitReport({
    required String targetId,
    required String targetType,
    required AppUser reporter,
    required ReportReason reason,
    String details = '',
  }) async {
    final result = await _repository.submitReport(
      targetId: targetId,
      targetType: targetType,
      reporter: reporter,
      reason: reason,
      details: details,
    );
    if (!result.isSuccess) {
      _errorMessage = result.errorMessage;
      notifyListeners();
      return false;
    }
    await loadAll(userId: reporter.id);
    return true;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
