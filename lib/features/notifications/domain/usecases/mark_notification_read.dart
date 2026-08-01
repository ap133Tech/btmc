// lib/features/notifications/domain/usecases/mark_notification_read.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

@injectable
class MarkNotificationRead extends UseCase<void, MarkNotificationReadParams> {
  const MarkNotificationRead(this._repository);

  final NotificationsRepository _repository;

  @override
  ResultVoid call(MarkNotificationReadParams params) =>
      _repository.markAsRead(params.id);
}

class MarkNotificationReadParams extends Equatable {
  const MarkNotificationReadParams({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}
