import 'package:equatable/equatable.dart';
import 'notification_item.dart';

class NotificationFeed extends Equatable {
  const NotificationFeed({
    required this.notifications,
    required this.unreadCount,
  });

  final List<NotificationItem> notifications;
  final int unreadCount;

  @override
  List<Object?> get props => [notifications, unreadCount];
}
