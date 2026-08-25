// lib/features/auth/domain/entities/user.dart

import 'package:equatable/equatable.dart';

/// Pure domain representation of an authenticated user, matching the API
/// contract's user object.
class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.mobileNumber,
    required this.roleId,
    required this.role,
    this.email,
    this.empId,
  });

  final int id;
  final String name;
  final String mobileNumber;
  final int roleId;

  /// Employee ID from the backend (v1.2.0).
  final String? empId;

  /// Role name, e.g. "Driver" or "Conductor".
  final String role;
  final String? email;

  bool get isDriver => role.toLowerCase() == 'driver';
  bool get isConductor => role.toLowerCase() == 'conductor';

  @override
  List<Object?> get props => [
    id,
    name,
    mobileNumber,
    roleId,
    role,
    email,
    empId,
  ];
}
