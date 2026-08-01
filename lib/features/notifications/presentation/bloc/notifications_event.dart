// lib/features/notifications/presentation/bloc/notifications_event.dart

part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

class NotificationsRequested extends NotificationsEvent {
  const NotificationsRequested();
}

class NotificationRead extends NotificationsEvent {
  const NotificationRead(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
