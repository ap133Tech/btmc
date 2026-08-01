// lib/features/device/domain/usecases/remove_device_token.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/device_repository.dart';

@injectable
class RemoveDeviceToken extends UseCase<void, NoParams> {
  const RemoveDeviceToken(this._repository);

  final DeviceRepository _repository;

  @override
  ResultVoid call(NoParams params) => _repository.removeToken();
}
