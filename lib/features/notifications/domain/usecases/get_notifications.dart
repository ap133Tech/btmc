// lib/features/notifications/domain/usecases/get_notifications.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/notification_feed.dart';
import '../repositories/notifications_repository.dart';

@injectable
class GetNotifications extends UseCase<NotificationFeed, NoParams> {
  const GetNotifications(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultFuture<NotificationFeed> call(NoParams params) =>
      _repository.getNotifications();
}
