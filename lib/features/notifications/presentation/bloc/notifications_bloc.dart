// lib/features/notifications/presentation/bloc/notifications_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/get_unread_count.dart';
import '../../domain/usecases/mark_all_notifications_read.dart';
import '../../domain/usecases/mark_notification_read.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

@injectable
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc(
    this._getNotifications,
    this._markRead,
    this._getUnreadCount,
    this._markAllRead,
  ) : super(const NotificationsState()) {
    on<NotificationsRequested>(_onRequested);
    on<NotificationRead>(_onRead);
    on<NotificationsUnreadCountRequested>(_onUnreadCountRequested);
    on<NotificationsMarkAllRead>(_onMarkAllRead);
  }

  final GetNotifications _getNotifications;
  final MarkNotificationRead _markRead;
  final GetUnreadCount _getUnreadCount;
  final MarkAllNotificationsRead _markAllRead;

  Future<void> _onRequested(
    NotificationsRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(status: NotificationsStatus.loading));
    final result = await _getNotifications(const NoParams());
    result.when(
      (feed) => emit(
        state.copyWith(
          status: NotificationsStatus.loaded,
          notifications: feed.notifications,
          unreadCount: feed.unreadCount,
        ),
      ),
      (failure) => emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onRead(
    NotificationRead event,
    Emitter<NotificationsState> emit,
  ) async {
    final result = await _markRead(MarkNotificationReadParams(id: event.id));
    result.when(
      (_) {
        final nowIso = DateTime.now().toIso8601String();
        final updated = state.notifications
            .map((n) => n.id == event.id ? n.copyWith(readAt: nowIso) : n)
            .toList();
        emit(state.copyWith(notifications: updated));
      },
      (failure) => emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onUnreadCountRequested(
    NotificationsUnreadCountRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final result = await _getUnreadCount(const NoParams());
    result.when(
      (count) => emit(state.copyWith(unreadCount: count)),
      (_) => null, // Ignore failure for badge polling
    );
  }

  Future<void> _onMarkAllRead(
    NotificationsMarkAllRead event,
    Emitter<NotificationsState> emit,
  ) async {
    final result = await _markAllRead(const NoParams());
    result.when(
      (_) {
        final nowIso = DateTime.now().toIso8601String();
        final updated = state.notifications
            .map((n) => n.copyWith(readAt: nowIso))
            .toList();
        emit(state.copyWith(notifications: updated, unreadCount: 0));
      },
      (failure) => emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}
