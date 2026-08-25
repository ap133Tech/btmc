// lib/features/notifications/data/repositories/notifications_repository_impl.dart

import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/entities/notification_feed.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';

@Injectable(as: NotificationsRepository)
class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._remote);

  final NotificationsRemoteDataSource _remote;

  @override
  ResultFuture<NotificationFeed> getNotifications() async {
    try {
      return Success(await _remote.getNotifications());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<int> getUnreadCount() async {
    try {
      return Success(await _remote.getUnreadCount());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultVoid markAsRead(int id) async {
    try {
      await _remote.markAsRead(id);
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultVoid markAllAsRead() async {
    try {
      await _remote.markAllAsRead();
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
