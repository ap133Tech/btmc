// lib/features/profile/data/models/profile_model.dart

import '../../domain/entities/profile.dart';

class ProfileModel extends Profile {
  const ProfileModel({
    required super.id,
    required super.name,
    required super.mobileNumber,
    required super.roleId,
    required super.role,
    super.email,
    super.profilePhotoUrl,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final role = json['role'];
    return ProfileModel(
      id: json['id'] as int,
      name: json['name'] as String,
      mobileNumber: json['mobile_number'] as String,
      roleId: json['role_id'] as int,
      role: role is Map ? role['name'] as String : (role as String? ?? ''),
      email: json['email'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
    );
  }
}
