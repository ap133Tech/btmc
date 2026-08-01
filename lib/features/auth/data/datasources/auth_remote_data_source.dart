// lib/features/auth/data/datasources/auth_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../models/user_model.dart';

/// Talks to the auth HTTP endpoints. Throws domain [Exception]s on failure
/// (Dio throws automatically on non-2xx); the repository maps them to failures.
abstract class AuthRemoteDataSource {
  Future<void> requestOtp(String mobileNumber);

  /// Returns the authenticated user plus the issued Sanctum token.
  Future<({UserModel user, String token})> verifyOtp({
    required String mobileNumber,
    required String otp,
  });

  Future<void> logout();
}

@Injectable(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<void> requestOtp(String mobileNumber) async {
    try {
      await _dio.post(
        '/auth/request-otp',
        data: {'mobile_number': mobileNumber},
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<({UserModel user, String token})> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/verify-otp',
        data: {'mobile_number': mobileNumber, 'otp': otp},
      );
      final data = response.data as Map<String, dynamic>;
      final user = UserModel.fromJson(
        extractObject(data, keys: const ['user']),
      );
      final token = data['access_token'] as String;
      return (user: user, token: token);
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } on DioException {
      // Logout should always succeed locally even if the server call fails.
    }
  }
}
