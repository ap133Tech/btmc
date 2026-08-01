// lib/features/auth/domain/usecases/verify_otp.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Verifies the OTP and completes login (step 2 of login).
@injectable
class VerifyOtp extends UseCase<User, VerifyOtpParams> {
  const VerifyOtp(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<User> call(VerifyOtpParams params) => _repository.verifyOtp(
        mobileNumber: params.mobileNumber,
        otp: params.otp,
      );
}

class VerifyOtpParams extends Equatable {
  const VerifyOtpParams({required this.mobileNumber, required this.otp});

  final String mobileNumber;
  final String otp;

  @override
  List<Object?> get props => [mobileNumber, otp];
}
