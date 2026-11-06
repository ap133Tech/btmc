// lib/features/profile/domain/entities/profile.dart

import 'package:equatable/equatable.dart';

/// The logged-in crew member's profile, matching the API user object.
class Profile extends Equatable {
  const Profile({
    required this.id,
    required this.name,
    required this.mobileNumber,
    required this.roleId,
    required this.role,
    this.empId,
    this.mobileNumber2,
    this.licenseNumber,
    this.licenseExpiryDate,
    this.aadhaarNumber,
    this.emergencyContact,
    this.address,
    this.joiningDate,
    this.status,
    this.email,
    this.profilePhotoUrl,
    this.aadhaarDocumentUrl,
    this.licenseDocumentUrl,
    this.aadhaarDocumentId,
    this.licenseDocumentId,
    this.aadhaarMimeType,
    this.licenseMimeType,
  });

  final int id;
  final String name;
  final String? empId;
  final String mobileNumber;
  final String? mobileNumber2;
  final String? licenseNumber;
  final String? licenseExpiryDate;
  final String? aadhaarNumber;
  final String? emergencyContact;
  final String? address;
  final String? joiningDate;
  final String? status;
  final int roleId;
  final String role;
  final String? email;

  /// Full public URL to the profile photo, or null if none.
  final String? profilePhotoUrl;

  /// Public / private streaming URL for uploaded Aadhaar document.
  final String? aadhaarDocumentUrl;

  /// Public / private streaming URL for uploaded Driving License document.
  final String? licenseDocumentUrl;

  /// Private document record ID for deleting Aadhaar document.
  final int? aadhaarDocumentId;

  /// Private document record ID for deleting Driving License document.
  final int? licenseDocumentId;

  /// MIME type for uploaded Aadhaar document (e.g. application/pdf, image/jpeg).
  final String? aadhaarMimeType;

  /// MIME type for uploaded Driving License document (e.g. application/pdf, image/jpeg).
  final String? licenseMimeType;

  bool get isDriver => role.toLowerCase() == 'driver';
  bool get isConductor => role.toLowerCase() == 'conductor';

  @override
  List<Object?> get props => [
    id,
    name,
    empId,
    mobileNumber,
    mobileNumber2,
    licenseNumber,
    licenseExpiryDate,
    aadhaarNumber,
    emergencyContact,
    address,
    joiningDate,
    status,
    roleId,
    role,
    email,
    profilePhotoUrl,
    aadhaarDocumentUrl,
    licenseDocumentUrl,
    aadhaarDocumentId,
    licenseDocumentId,
    aadhaarMimeType,
    licenseMimeType,
  ];
}
