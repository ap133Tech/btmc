// lib/features/notifications/domain/entities/notification_item.dart

import 'package:equatable/equatable.dart';

/// A notification feed item (matches the API contract's notification object).
class NotificationItem extends Equatable {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.readAt,
  });

  final int id;
  final String title;
  final String body;
  final String createdAt;
  final String? readAt;

  bool get isRead => readAt != null;

  NotificationItem copyWith({String? readAt}) {
    return NotificationItem(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  @override
  List<Object?> get props => [id, title, body, createdAt, readAt];
}
