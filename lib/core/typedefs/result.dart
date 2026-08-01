// lib/core/typedefs/result.dart

import 'package:multiple_result/multiple_result.dart';

import '../error/failures.dart';

/// A synchronous result: either a success value [T] or a [Failure].
///
/// We standardise on `Result<Success, Error>` from the `multiple_result`
/// package, so the success type is always first and the [Failure] second.
typedef ResultOf<T> = Result<T, Failure>;

/// An asynchronous [ResultOf] returned by repositories and use cases.
typedef ResultFuture<T> = Future<Result<T, Failure>>;

/// Convenience for operations that succeed without a meaningful value.
typedef ResultVoid = Future<Result<void, Failure>>;
