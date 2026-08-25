// lib/features/auth/data/models/user_model.dart

import '../../domain/entities/user.dart';

/// Data-layer representation of [User] that knows how to (de)serialise JSON.
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.mobileNumber,
    required super.roleId,
    required super.role,
    super.email,
    super.empId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final role = json['role'];
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      mobileNumber: (json['mobile_number'] ?? '') as String,
      roleId: json['role_id'] as int,
      role: role is Map ? role['name'] as String : (role as String? ?? ''),
      email: json['email'] as String?,
      empId: json['emp_id'] as String?,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'mobile_number': mobileNumber,
    'role_id': roleId,
    'role': role,
    'email': email,
    'emp_id': empId,
  };
}
