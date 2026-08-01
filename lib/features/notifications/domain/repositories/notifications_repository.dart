// lib/features/notifications/domain/repositories/notifications_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/notification_item.dart';

abstract class NotificationsRepository {
  ResultFuture<List<NotificationItem>> getNotifications();

  ResultVoid markAsRead(int id);
}
