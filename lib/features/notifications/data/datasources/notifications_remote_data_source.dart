// lib/features/notifications/data/datasources/notifications_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../models/notification_item_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<List<NotificationItemModel>> getNotifications();

  Future<void> markAsRead(int id);
}

@Injectable(as: NotificationsRemoteDataSource)
class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  const NotificationsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<NotificationItemModel>> getNotifications() async {
    try {
      final response = await _dio.get('/notifications');
      // Paginated: `{ "notifications": { "data": [...] } }`.
      return extractList(response.data, keys: const ['notifications'])
          .map(
            (e) => NotificationItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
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
}
