// lib/features/auth/domain/usecases/request_otp.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Sends an OTP to the user's mobile number (step 1 of login).
@injectable
class RequestOtp extends UseCase<void, RequestOtpParams> {
  const RequestOtp(this._repository);

  final AuthRepository _repository;

  @override
  ResultVoid call(RequestOtpParams params) =>
      _repository.requestOtp(params.mobileNumber);
}

class RequestOtpParams extends Equatable {
  const RequestOtpParams({required this.mobileNumber});

  final String mobileNumber;

  @override
  List<Object?> get props => [mobileNumber];
}
