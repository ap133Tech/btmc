// lib/features/notifications/domain/usecases/get_notifications.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/notification_item.dart';
import '../repositories/notifications_repository.dart';

@injectable
class GetNotifications extends UseCase<List<NotificationItem>, NoParams> {
  const GetNotifications(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultFuture<List<NotificationItem>> call(NoParams params) =>
      _repository.getNotifications();
}
