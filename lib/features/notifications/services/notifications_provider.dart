import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notifications_service.dart';
import '../models/notification_model.dart';
import '../../../core/services/mock_mode.dart';
import '../../../core/services/mock_data.dart';

final notificationsServiceProvider = Provider<NotificationsService>((ref) {
  return NotificationsService();
});

final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  if (MockMode.enabled) {
    return Stream.value(MockData.notifications);
  }
  return ref.watch(notificationsServiceProvider).getNotifications();
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.whenData((list) {
    return list.where((n) => n.isRead != true).length;
  }).value ?? 0;
});
