import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

@injectable
class GetUnreadCount extends UseCase<int, NoParams> {
  const GetUnreadCount(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultFuture<int> call(NoParams params) => _repository.getUnreadCount();
}
