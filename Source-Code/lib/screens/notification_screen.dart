import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../models/service_request.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/request_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import 'request_detail_screen.dart';

/// Dedicated Notifications screen with unread indicators, mark-as-read, and navigation.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({
    super.key,
    required this.authProvider,
    required this.requestProvider,
    required this.notificationProvider,
  });

  final AuthProvider authProvider;
  final RequestProvider requestProvider;
  final NotificationProvider notificationProvider;

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _unreadOnly = false;

  IconData _iconFor(NotificationType type) => switch (type) {
        NotificationType.statusUpdate => Icons.sync_alt_rounded,
        NotificationType.newComment => Icons.chat_bubble_outline_rounded,
        NotificationType.participation => Icons.groups_outlined,
        NotificationType.reminder => Icons.alarm_outlined,
        NotificationType.system => Icons.info_outline_rounded,
      };

  Future<void> _openNotification(AppNotification item) async {
    if (!item.isRead) {
      await widget.notificationProvider.markAsRead(item.id);
    }
    if (!mounted) return;

    final targetId = item.relatedRequestId;
    if (targetId == null || targetId.isEmpty) return;

    ServiceRequest? matched;
    for (final req in widget.requestProvider.requests) {
      if (req.id == targetId) {
        matched = req;
        break;
      }
    }
    if (matched == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Related request is no longer available.')),
      );
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RequestDetailScreen(
          requestId: matched!.id,
          authProvider: widget.authProvider,
          requestProvider: widget.requestProvider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.notificationProvider, widget.requestProvider]),
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final allNotes = widget.notificationProvider.notifications;
        final unreadCount = widget.notificationProvider.unreadCount;
        final visible = _unreadOnly ? allNotes.where((n) => !n.isRead).toList() : allNotes;

        return Scaffold(
          appBar: AppBar(
            title: Text(unreadCount > 0 ? 'Notifications ($unreadCount)' : 'Notifications'),
            actions: [
              TextButton.icon(
                onPressed: unreadCount > 0 ? widget.notificationProvider.markAllAsRead : null,
                icon: const Icon(Icons.done_all, size: 18),
                label: const Text('Mark all read'),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: widget.notificationProvider.refresh,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text('All (${allNotes.length})'),
                        selected: !_unreadOnly,
                        onSelected: (_) => setState(() => _unreadOnly = false),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text('Unread ($unreadCount)'),
                        selected: _unreadOnly,
                        onSelected: (_) => setState(() => _unreadOnly = true),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: visible.isEmpty
                      ? ListView(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 64),
                              child: Column(
                                children: [
                                  Icon(
                                    _unreadOnly
                                        ? Icons.mark_email_read_outlined
                                        : Icons.notifications_none_rounded,
                                    size: 48,
                                    color: colors.outline,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _unreadOnly ? 'All caught up!' : 'No notifications yet',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _unreadOnly
                                        ? 'You have no unread notifications right now.'
                                        : 'Updates on status changes, joins, and comments will appear here.',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                          itemCount: visible.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = visible[index];
                            final isUnread = !item.isRead;
                            final hasLink =
                                item.relatedRequestId != null && item.relatedRequestId!.isNotEmpty;

                            return Card(
                              color: isUnread
                                  ? colors.primaryContainer.withValues(alpha: 0.28)
                                  : colors.surface,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => _openNotification(item),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: (isUnread
                                                      ? AppColors.primary
                                                      : colors.onSurfaceVariant)
                                                  .withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              _iconFor(item.type),
                                              size: 20,
                                              color: isUnread
                                                  ? AppColors.primary
                                                  : colors.onSurfaceVariant,
                                            ),
                                          ),
                                          if (isUnread)
                                            Positioned(
                                              right: -2,
                                              top: -2,
                                              child: Container(
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: colors.surface,
                                                    width: 1.5,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    item.title,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                          fontWeight: isUnread
                                                              ? FontWeight.w800
                                                              : FontWeight.w600,
                                                        ),
                                                  ),
                                                ),
                                                Text(
                                                  DateFormatter.formatRelative(item.createdAt),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(color: colors.onSurfaceVariant),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              item.body,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(color: colors.onSurfaceVariant),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Text(
                                                  item.type.label,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: isUnread
                                                            ? AppColors.primary
                                                            : colors.onSurfaceVariant,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                ),
                                                if (hasLink) ...[
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '• Open request →',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .labelSmall
                                                        ?.copyWith(
                                                          color: AppColors.primary,
                                                          fontWeight: FontWeight.w700,
                                                        ),
                                                  ),
                                                ],
                                                const Spacer(),
                                                if (isUnread)
                                                  TextButton.icon(
                                                    style: TextButton.styleFrom(
                                                      visualDensity: VisualDensity.compact,
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                    ),
                                                    onPressed: () => widget.notificationProvider
                                                        .markAsRead(item.id),
                                                    icon: const Icon(Icons.check, size: 14),
                                                    label: const Text('Mark read'),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
