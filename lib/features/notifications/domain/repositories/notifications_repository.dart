// lib/features/notifications/domain/repositories/notifications_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/notification_feed.dart';
import '../entities/notification_item.dart';

abstract class NotificationsRepository {
  ResultFuture<NotificationFeed> getNotifications();

  ResultFuture<int> getUnreadCount();

  ResultVoid markAsRead(int id);

  ResultVoid markAllAsRead();
}
