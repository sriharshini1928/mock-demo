import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../repositories/local_service_request_repository.dart';
import '../repositories/service_request_repository.dart';

/// Reactive controller managing Servixa in-app notifications.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider({ServiceRequestRepository? repository})
      : _repository = repository ?? LocalServiceRequestRepository();

  final ServiceRequestRepository _repository;
  List<AppNotification> _notifications = [];
  bool _isLoading = false;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  bool get isLoading => _isLoading;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    _notifications = await _repository.loadNotifications();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    await _repository.markNotificationRead(notificationId);
    _notifications = _notifications
        .map((n) => n.id == notificationId ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    await _repository.markAllNotificationsRead();
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }
}
