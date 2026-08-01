// lib/features/device/data/datasources/device_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';

abstract class DeviceRemoteDataSource {
  Future<void> registerToken({
    required String fcmToken,
    required String platform,
  });

  Future<void> removeToken();
}

@Injectable(as: DeviceRemoteDataSource)
class DeviceRemoteDataSourceImpl implements DeviceRemoteDataSource {
  const DeviceRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<void> registerToken({
    required String fcmToken,
    required String platform,
  }) async {
    try {
      await _dio.post(
        '/device-tokens',
        data: {'fcm_token': fcmToken, 'platform': platform},
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<void> removeToken() async {
    try {
      await _dio.delete('/device-tokens');
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
