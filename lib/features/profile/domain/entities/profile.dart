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
    this.email,
  });

  final int id;
  final String name;
  final String mobileNumber;
  final int roleId;
  final String role;
  final String? email;

  @override
  List<Object?> get props => [id, name, mobileNumber, roleId, role, email];
}
