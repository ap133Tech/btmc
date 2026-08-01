// lib/features/notifications/data/models/notification_item_model.dart

import '../../domain/entities/notification_item.dart';

class NotificationItemModel extends NotificationItem {
  const NotificationItemModel({
    required super.id,
    required super.title,
    required super.body,
    required super.createdAt,
    super.readAt,
  });

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    return NotificationItemModel(
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: json['created_at'] as String,
      readAt: json['read_at'] as String?,
    );
  }
}
