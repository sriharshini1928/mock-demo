import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../models/service_request.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/request_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import 'request_detail_screen.dart';

/// Activity hub showing Created, Joined, Followed requests, and Notifications.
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
        final notifications = notificationProvider.notifications;
        final unread = notificationProvider.unreadCount;

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Activity'),
              actions: [
                if (unread > 0)
                  TextButton(
                    onPressed: notificationProvider.markAllAsRead,
                    child: const Text('Mark all read'),
                  ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Created (${created.length})'),
                  Tab(text: 'Joined (${joined.length})'),
                  Tab(text: 'Following (${followed.length})'),
                  Tab(text: unread > 0 ? 'Alerts ($unread)' : 'Alerts'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _RequestListTab(
                  requests: created,
                  emptyTitle: 'No created requests yet',
                  emptySubtitle: 'Requests you post will appear here for easy tracking.',
                  onTap: (r) => _openDetail(context, r),
                ),
                _RequestListTab(
                  requests: joined,
                  emptyTitle: 'No joined requests yet',
                  emptySubtitle: 'Join an open request from Explore to help neighbors.',
                  onTap: (r) => _openDetail(context, r),
                ),
                _RequestListTab(
                  requests: followed,
                  emptyTitle: 'Not following any requests',
                  emptySubtitle: 'Tap the bookmark icon on any request to follow its status.',
                  onTap: (r) => _openDetail(context, r),
                ),
                notifications.isEmpty
                    ? const Center(child: Text('No notifications yet.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                        itemCount: notifications.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final note = notifications[index];
                          return Card(
                            child: ListTile(
                              leading: Icon(
                                note.isRead
                                    ? Icons.notifications_none
                                    : Icons.notifications_active,
                                color: note.isRead ? null : AppColors.primary,
                              ),
                              title: Text(
                                note.title,
                                style: TextStyle(
                                  fontWeight: note.isRead ? FontWeight.w500 : FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(note.body),
                              trailing: Text(
                                DateFormatter.formatRelative(note.createdAt),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              onTap: () {
                                notificationProvider.markAsRead(note.id);
                                if (note.relatedRequestId != null) {
                                  for (final r in all) {
                                    if (r.id == note.relatedRequestId) {
                                      _openDetail(context, r);
                                      break;
                                    }
                                  }
                                }
                              },
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RequestListTab extends StatelessWidget {
  const _RequestListTab({
    required this.requests,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onTap,
  });

  final List<ServiceRequest> requests;
  final String emptyTitle;
  final String emptySubtitle;
  final ValueChanged<ServiceRequest> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (requests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inbox_outlined, size: 42, color: colors.outline),
              const SizedBox(height: 10),
              Text(
                emptyTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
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
      );
    }

    return ListView.separated(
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
        return Card(
          child: ListTile(
            onTap: () => onTap(req),
            title: Text(req.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${req.category.label} · ${req.location} · ${DateFormatter.formatRelative(req.updatedAt)}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                req.status.label,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
              ),
            ),
          ),
        );
      },
    );
  }
}
