// lib/features/device/domain/usecases/register_device_token.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/device_repository.dart';

@injectable
class RegisterDeviceToken extends UseCase<void, RegisterDeviceTokenParams> {
  const RegisterDeviceToken(this._repository);

  final DeviceRepository _repository;

  @override
  ResultVoid call(RegisterDeviceTokenParams params) =>
      _repository.registerToken(
        fcmToken: params.fcmToken,
        platform: params.platform,
      );
}

class RegisterDeviceTokenParams extends Equatable {
  const RegisterDeviceTokenParams({
    required this.fcmToken,
    this.platform = 'android',
  });

  final String fcmToken;
  final String platform;

  @override
  List<Object?> get props => [fcmToken, platform];
}
