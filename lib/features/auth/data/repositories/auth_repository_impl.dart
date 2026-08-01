// lib/features/auth/data/repositories/auth_repository_impl.dart

import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

/// Coordinates the remote and local data sources and converts any thrown
/// exception into a typed [Failure], so callers only deal with [Result]s.
@Injectable(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote, this._local);

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  ResultVoid requestOtp(String mobileNumber) async {
    try {
      await _remote.requestOtp(mobileNumber);
      return const Success(null);
    } catch (e) {
      return Error(_mapError(e));
    }
  }

  @override
  ResultFuture<User> verifyOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    try {
      final result = await _remote.verifyOtp(
        mobileNumber: mobileNumber,
        otp: otp,
      );
      await _local.cacheSession(user: result.user, token: result.token);
      return Success(result.user);
    } catch (e) {
      return Error(_mapError(e));
    }
  }

  @override
  ResultVoid logout() async {
    try {
      await _remote.logout();
      await _local.clearSession();
      return const Success(null);
    } catch (e) {
      // Even if the remote logout failed, make sure local creds are gone.
      await _local.clearSession();
      return const Success(null);
    }
  }

  @override
  ResultFuture<bool> isAuthenticated() async {
    try {
      final hasToken = await _local.hasToken();
      return Success(hasToken);
    } catch (e) {
      return Error(_mapError(e));
    }
  }

  /// Maps data-layer exceptions to presentation-friendly failures.
  Failure _mapError(Object error) {
    return switch (error) {
      UnauthorizedException(:final message) => UnauthorizedFailure(message),
      NetworkException(:final message) => NetworkFailure(message),
      ServerException(:final message, :final statusCode) =>
        ServerFailure(message, statusCode: statusCode),
      CacheException(:final message) => CacheFailure(message),
      _ => const UnknownFailure(),
    };
  }
}
