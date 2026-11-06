// lib/features/profile/domain/usecases/update_profile.dart

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileParams extends Equatable {
  const UpdateProfileParams({
    this.mobileNumber2,
    this.licenseNumber,
    this.licenseExpiryDate,
    this.licenseDocumentPath,
    this.aadhaarDocumentPath,
    this.isDriver = true,
  });

  final String? mobileNumber2;
  final String? licenseNumber;
  final String? licenseExpiryDate;
  final String? licenseDocumentPath;
  final String? aadhaarDocumentPath;
  final bool isDriver;

  bool get hasFiles =>
      (isDriver &&
          licenseDocumentPath != null &&
          licenseDocumentPath!.isNotEmpty) ||
      (aadhaarDocumentPath != null && aadhaarDocumentPath!.isNotEmpty);

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (mobileNumber2 != null) {
      map['mobile_number_2'] = mobileNumber2;
    }
    // Conductors are prohibited from sending license_number or license_expiry_date (422)
    if (isDriver) {
      if (licenseNumber != null) {
        map['license_number'] = licenseNumber;
      }
      if (licenseExpiryDate != null) {
        map['license_expiry_date'] = licenseExpiryDate;
      }
    }
    return map;
  }

  @override
  List<Object?> get props => [
    mobileNumber2,
    licenseNumber,
    licenseExpiryDate,
    licenseDocumentPath,
    aadhaarDocumentPath,
    isDriver,
  ];
}

@injectable
class UpdateProfile extends UseCase<Profile, UpdateProfileParams> {
  const UpdateProfile(this._repository);

  final ProfileRepository _repository;

  @override
  ResultFuture<Profile> call(UpdateProfileParams params) =>
      _repository.updateProfile(params);
}
