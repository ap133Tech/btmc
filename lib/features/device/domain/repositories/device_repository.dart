// lib/features/device/domain/repositories/device_repository.dart

import '../../../../core/typedefs/result.dart';

abstract class DeviceRepository {
  /// Registers/updates the FCM token for push notifications (call after login).
  ResultVoid registerToken({
    required String fcmToken,
    required String platform,
  });

  /// Removes this device's FCM token (call on logout).
  ResultVoid removeToken();
}
