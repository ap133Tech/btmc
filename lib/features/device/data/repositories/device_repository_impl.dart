// lib/features/device/data/repositories/device_repository_impl.dart

import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/repositories/device_repository.dart';
import '../datasources/device_remote_data_source.dart';

@Injectable(as: DeviceRepository)
class DeviceRepositoryImpl implements DeviceRepository {
  const DeviceRepositoryImpl(this._remote);

  final DeviceRemoteDataSource _remote;

  @override
  ResultVoid registerToken({
    required String fcmToken,
    required String platform,
  }) async {
    try {
      await _remote.registerToken(fcmToken: fcmToken, platform: platform);
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultVoid removeToken() async {
    try {
      await _remote.removeToken();
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
