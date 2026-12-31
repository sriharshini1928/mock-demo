import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../models/service_request.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/request_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import '../utils/status_transition.dart';
import 'notification_screen.dart';
import 'request_detail_screen.dart';
import 'request_form_screen.dart';

/// Activity hub with Created, Joined, Following, and Resolved/Closed tabs plus quick actions.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({
    super.key,
    required this.authProvider,
    required this.requestProvider,
    required this.notificationProvider,
  });

  final AuthProvider authProvider;
  final RequestProvider requestProvider;
  final NotificationProvider notificationProvider;

  AppUser get _actor =>
      authProvider.currentUser ??
      AppUser(
        id: 'u_maya',
        name: 'Maya Rao',
        email: 'maya@servixa.local',
        role: UserRole.member,
        joinedAt: DateTime.now(),
      );

  void _openDetail(BuildContext context, ServiceRequest request) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RequestDetailScreen(
          requestId: request.id,
          authProvider: authProvider,
          requestProvider: requestProvider,
        ),
      ),
    );
  }

  void _openNotifications(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => NotificationScreen(
          authProvider: authProvider,
          requestProvider: requestProvider,
          notificationProvider: notificationProvider,
        ),
      ),
    );
  }

  void _openEdit(BuildContext context, ServiceRequest request) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RequestFormScreen(
          authProvider: authProvider,
          requestProvider: requestProvider,
          existingRequest: request,
          onSubmitted: (_) => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    await Future.wait([
      requestProvider.loadAll(userId: _actor.id),
      notificationProvider.refresh(),
    ]);
  }

  Future<void> _transition(
    BuildContext context,
    ServiceRequest request,
    RequestStatus target,
  ) async {
    if (target == RequestStatus.cancelled) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Cancel request?'),
          content: Text('Cancel "${request.title}" permanently?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Cancel request'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    final ok = await requestProvider.transitionStatus(
      requestId: request.id,
      nextStatus: target,
      actor: _actor,
      note: 'Updated from Activity',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Moved "${request.title}" to ${target.label}.'
              : (requestProvider.errorMessage ?? 'Action not permitted.'),
        ),
      ),
    );
  }

  Future<void> _withdraw(BuildContext context, ServiceRequest request) async {
    final ok = await requestProvider.withdrawFromRequest(
      requestId: request.id,
      actor: _actor,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Withdrew from "${request.title}".'
              : (requestProvider.errorMessage ?? 'Could not withdraw.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([authProvider, requestProvider, notificationProvider]),
      builder: (context, _) {
        final uid = _actor.id;
        final all = requestProvider.requests;
        final created = all.where((r) => r.createdByUserId == uid).toList();
        final joined = all.where((r) => requestProvider.hasJoined(r.id, uid)).toList();
        final followed = all.where((r) => requestProvider.isFollowing(r.id)).toList();
        final closed = all.where((r) => r.status.isTerminal).toList();
        final unread = notificationProvider.unreadCount;

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Activity'),
              actions: [
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () => _openNotifications(context),
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.notifications_outlined),
                  ),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Created (${created.length})'),
                  Tab(text: 'Joined (${joined.length})'),
                  Tab(text: 'Following (${followed.length})'),
                  Tab(text: 'Resolved/Closed (${closed.length})'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _buildTab(
                  context,
                  requests: created,
                  emptyTitle: 'No created requests yet',
                  emptySubtitle: 'Requests you post appear here with edit and status controls.',
                  showCreatedActions: true,
                ),
                _buildTab(
                  context,
                  requests: joined,
                  emptyTitle: 'No joined requests yet',
                  emptySubtitle: 'Join open requests from Explore to help neighbors.',
                  showJoinedActions: true,
                ),
                _buildTab(
                  context,
                  requests: followed,
                  emptyTitle: 'Not following any requests',
                  emptySubtitle: 'Bookmark any request to track status changes here.',
                  showFollowActions: true,
                ),
                _buildTab(
                  context,
                  requests: closed,
                  emptyTitle: 'No resolved or closed requests',
                  emptySubtitle: 'Completed, resolved, and cancelled items are archived here.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTab(
    BuildContext context, {
    required List<ServiceRequest> requests,
    required String emptyTitle,
    required String emptySubtitle,
    bool showCreatedActions = false,
    bool showJoinedActions = false,
    bool showFollowActions = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    if (requests.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 64),
              child: Column(
                children: [
                  Icon(Icons.inbox_outlined, size: 44, color: colors.outline),
                  const SizedBox(height: 12),
                  Text(
                    emptyTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    emptySubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        itemCount: requests.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final req = requests[index];
          final statusColor = switch (req.status) {
            RequestStatus.resolved || RequestStatus.completed => AppColors.success,
            RequestStatus.inProgress => AppColors.warning,
            RequestStatus.cancelled => AppColors.error,
            _ => AppColors.primary,
          };
          final canEdit = req.createdByUserId == _actor.id &&
              (req.status == RequestStatus.open || req.status == RequestStatus.inProgress);
          final canResolve = StatusTransition.evaluate(
            request: req,
            nextStatus: RequestStatus.resolved,
            actor: _actor,
          ).isAllowed;
          final canCancel = StatusTransition.evaluate(
            request: req,
            nextStatus: RequestStatus.cancelled,
            actor: _actor,
          ).isAllowed;

          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _openDetail(context, req),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            req.title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            req.status.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${req.category.label} · ${req.location} · ${DateFormatter.formatRelative(req.updatedAt)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          ),
                          onPressed: () => _openDetail(context, req),
                          icon: const Icon(Icons.open_in_new, size: 15),
                          label: const Text('Details'),
                        ),
                        if (showCreatedActions && canEdit)
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            ),
                            onPressed: () => _openEdit(context, req),
                            icon: const Icon(Icons.edit_outlined, size: 15),
                            label: const Text('Edit'),
                          ),
                        if ((showCreatedActions || showJoinedActions) && canResolve)
                          FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            ),
                            onPressed: () => _transition(context, req, RequestStatus.resolved),
                            icon: const Icon(Icons.check_circle_outline, size: 15),
                            label: const Text('Resolve'),
                          ),
                        if (showCreatedActions && canCancel)
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              foregroundColor: AppColors.error,
                            ),
                            onPressed: () => _transition(context, req, RequestStatus.cancelled),
                            icon: const Icon(Icons.cancel_outlined, size: 15),
                            label: const Text('Cancel'),
                          ),
                        if (showJoinedActions && !req.status.isTerminal)
                          TextButton.icon(
                            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                            onPressed: () => _withdraw(context, req),
                            icon: const Icon(Icons.logout_outlined, size: 15),
                            label: const Text('Withdraw'),
                          ),
                        if (showFollowActions)
                          TextButton.icon(
                            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                            onPressed: () => requestProvider.toggleFollow(
                              requestId: req.id,
                              userId: _actor.id,
                            ),
                            icon: const Icon(Icons.bookmark_remove_outlined, size: 15),
                            label: const Text('Unfollow'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
