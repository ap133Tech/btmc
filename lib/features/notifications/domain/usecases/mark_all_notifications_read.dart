import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

@injectable
class MarkAllNotificationsRead extends UseCase<void, NoParams> {
  const MarkAllNotificationsRead(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultFuture<void> call(NoParams params) => _repository.markAllAsRead();
}
