// lib/features/profile/data/models/profile_model.dart

import '../../domain/entities/profile.dart';

class ProfileModel extends Profile {
  const ProfileModel({
    required super.id,
    required super.name,
    required super.mobileNumber,
    required super.roleId,
    required super.role,
    super.empId,
    super.mobileNumber2,
    super.licenseNumber,
    super.licenseExpiryDate,
    super.aadhaarNumber,
    super.emergencyContact,
    super.address,
    super.joiningDate,
    super.status,
    super.email,
    super.profilePhotoUrl,
    super.aadhaarDocumentUrl,
    super.licenseDocumentUrl,
    super.aadhaarDocumentId,
    super.licenseDocumentId,
    super.aadhaarMimeType,
    super.licenseMimeType,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final role = json['role'];
    String? aadhaarUrl =
        (json['aadhaar_document_url'] ??
                json['aadhaar_document'] ??
                json['aadhaar_url'])
            as String?;

    String? licenseUrl =
        (json['license_document_url'] ??
                json['license_document'] ??
                json['license_url'])
            as String?;

    int? aadhaarId = json['aadhaar_document_id'] as int?;
    int? licenseId = json['license_document_id'] as int?;

    String? aadhaarMime;
    String? licenseMime;

    if (json['documents'] is List) {
      final docs = json['documents'] as List;
      for (final doc in docs) {
        if (doc is Map<String, dynamic>) {
          final type = (doc['document_type'] ?? '').toString().toLowerCase();
          final url = (doc['file_url'] ?? doc['url']) as String?;
          final id = doc['id'] as int?;
          final mime = doc['mime_type'] as String?;
          if (url != null && url.isNotEmpty) {
            if (type.contains('aadhaar')) {
              aadhaarUrl ??= url;
              aadhaarId ??= id;
              aadhaarMime ??= mime;
            } else if (type.contains('license') || type.contains('driving')) {
              licenseUrl ??= url;
              licenseId ??= id;
              licenseMime ??= mime;
            }
          }
        }
      }
    }

    return ProfileModel(
      id: json['id'] as int,
      name: (json['name'] ?? '') as String,
      mobileNumber: (json['mobile_number'] ?? '') as String,
      mobileNumber2: json['mobile_number_2'] as String?,
      empId: json['emp_id'] as String?,
      licenseNumber: json['license_number'] as String?,
      licenseExpiryDate: json['license_expiry_date'] as String?,
      aadhaarNumber: json['aadhaar_number'] as String?,
      emergencyContact: json['emergency_contact'] as String?,
      address: json['address'] as String?,
      joiningDate: json['joining_date'] as String?,
      status: json['status'] as String?,
      roleId:
          json['role_id'] as int? ??
          (role is Map ? (role['id'] as int? ?? 0) : 0),
      role: role is Map
          ? (role['name'] as String? ?? '')
          : (role as String? ?? ''),
      email: json['email'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      aadhaarDocumentUrl: aadhaarUrl,
      licenseDocumentUrl: licenseUrl,
      aadhaarDocumentId: aadhaarId,
      licenseDocumentId: licenseId,
      aadhaarMimeType: aadhaarMime,
      licenseMimeType: licenseMime,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emp_id': empId,
    'mobile_number': mobileNumber,
    'mobile_number_2': mobileNumber2,
    'license_number': licenseNumber,
    'license_expiry_date': licenseExpiryDate,
    'aadhaar_number': aadhaarNumber,
    'emergency_contact': emergencyContact,
    'address': address,
    'joining_date': joiningDate,
    'status': status,
    'role_id': roleId,
    'role': role,
    'email': email,
    'profile_photo_url': profilePhotoUrl,
    'aadhaar_document_url': aadhaarDocumentUrl,
    'license_document_url': licenseDocumentUrl,
    'aadhaar_document_id': aadhaarDocumentId,
    'license_document_id': licenseDocumentId,
    'aadhaar_mime_type': aadhaarMimeType,
    'license_mime_type': licenseMimeType,
  };
}
