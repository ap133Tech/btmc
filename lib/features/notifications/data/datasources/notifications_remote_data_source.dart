// lib/features/notifications/data/datasources/notifications_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../../domain/entities/notification_feed.dart';
import '../models/notification_item_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<NotificationFeed> getNotifications();

  Future<int> getUnreadCount();

  Future<void> markAsRead(int id);

  Future<void> markAllAsRead();
}

@Injectable(as: NotificationsRemoteDataSource)
class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  const NotificationsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<NotificationFeed> getNotifications() async {
    try {
      final response = await _dio.get('/notifications');
      final notifications =
          extractList(response.data, keys: const ['notifications'])
              .map(
                (e) =>
                    NotificationItemModel.fromJson(e as Map<String, dynamic>),
              )
              .toList();
      final unreadCount = response.data['unread_count'] as int? ?? 0;

      return NotificationFeed(
        notifications: notifications,
        unreadCount: unreadCount,
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<int> getUnreadCount() async {
    try {
      final response = await _dio.get('/notifications/unread-count');
      return response.data['unread_count'] as int? ?? 0;
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<void> markAsRead(int id) async {
    try {
      await _dio.patch('/notifications/$id/read');
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      await _dio.post('/notifications/mark-all-read');
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
