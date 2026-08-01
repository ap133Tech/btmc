// lib/core/usecase/usecase.dart

import 'package:equatable/equatable.dart';

import '../typedefs/result.dart';

/// Base contract for a use case that takes [Params] and returns [Type].
///
/// Use cases hold a single unit of business logic and are the only thing the
/// presentation layer (blocs) talks to in the domain layer.
abstract class UseCase<T, Params> {
  const UseCase();

  ResultFuture<T> call(Params params);
}

/// Marker for use cases that don't need any parameters.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
