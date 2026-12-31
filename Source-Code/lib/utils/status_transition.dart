import '../models/app_user.dart';
import '../models/service_request.dart';

/// Result of validating a request status transition or participation action.
class TransitionDecision {
  const TransitionDecision.allowed()
      : isAllowed = true,
        reason = null;

  const TransitionDecision.denied(this.reason) : isAllowed = false;

  final bool isAllowed;
  final String? reason;
}

/// Enforces Servixa lifecycle rules:
///   open -> inProgress | cancelled
///   inProgress -> resolved | cancelled
/// Terminal states (`resolved`, `completed`, `cancelled`) are permanently locked.
abstract final class StatusTransition {
  static const Map<RequestStatus, Set<RequestStatus>> _allowedNext = {
    RequestStatus.open: {RequestStatus.inProgress, RequestStatus.cancelled},
    RequestStatus.assigned: {RequestStatus.inProgress, RequestStatus.cancelled},
    RequestStatus.inProgress: {RequestStatus.resolved, RequestStatus.cancelled},
    RequestStatus.resolved: {},
    RequestStatus.completed: {},
    RequestStatus.cancelled: {},
  };

  /// Returns true if [status] cannot transition to any other state.
  static bool isTerminal(RequestStatus status) => status.isTerminal;

  /// Returns valid next statuses from [current] (ignoring actor permissions).
  static Set<RequestStatus> allowedTargets(RequestStatus current) {
    return _allowedNext[current] ?? const {};
  }

  /// Validates whether [actor] can move [request] to [nextStatus].
  static TransitionDecision evaluate({
    required ServiceRequest request,
    required RequestStatus nextStatus,
    required AppUser actor,
  }) {
    final current = request.status;

    if (isTerminal(current)) {
      return TransitionDecision.denied(
        'Cannot change status from terminal state "${current.label}".',
      );
    }

    if (current == nextStatus) {
      return TransitionDecision.denied(
        'Request is already "${current.label}".',
      );
    }

    if (!allowedTargets(current).contains(nextStatus)) {
      return TransitionDecision.denied(
        'Invalid transition from "${current.label}" to "${nextStatus.label}".',
      );
    }

    final isCreator = actor.id == request.createdByUserId;
    final isAssignee = request.assignedToUserId != null && actor.id == request.assignedToUserId;
    final isModerator = actor.role == UserRole.moderator;
    final isResponder = actor.role == UserRole.provider || actor.role == UserRole.volunteer;

    switch (nextStatus) {
      case RequestStatus.inProgress:
        if (isModerator || isAssignee || (isResponder && !isCreator)) {
          return const TransitionDecision.allowed();
        }
        return const TransitionDecision.denied(
          'Only a provider, volunteer, assignee, or moderator can start a request.',
        );

      case RequestStatus.resolved:
        if (isModerator || isCreator || isAssignee) {
          return const TransitionDecision.allowed();
        }
        return const TransitionDecision.denied(
          'Only the creator, assigned responder, or moderator can mark a request resolved.',
        );

      case RequestStatus.cancelled:
        if (isCreator || isModerator) {
          return const TransitionDecision.allowed();
        }
        return const TransitionDecision.denied(
          'Only the request creator or a moderator can cancel this request.',
        );

      case RequestStatus.open:
      case RequestStatus.assigned:
      case RequestStatus.completed:
        return TransitionDecision.denied(
          'Transition to "${nextStatus.label}" is not permitted.',
        );
    }
  }

  /// Validates whether [actor] may join/participate in [request].
  static TransitionDecision evaluateJoin({
    required ServiceRequest request,
    required AppUser actor,
    required int activeParticipantCount,
    bool alreadyJoined = false,
  }) {
    if (isTerminal(request.status)) {
      return TransitionDecision.denied(
        'Cannot join a request that is "${request.status.label}".',
      );
    }

    if (actor.id == request.createdByUserId) {
      return const TransitionDecision.denied(
        'Creators cannot join their own service request.',
      );
    }

    if (alreadyJoined) {
      return const TransitionDecision.denied(
        'You have already joined this service request.',
      );
    }

    if (activeParticipantCount >= request.maxParticipants) {
      return const TransitionDecision.denied(
        'This request has reached its maximum number of participants.',
      );
    }

    return const TransitionDecision.allowed();
  }
}
