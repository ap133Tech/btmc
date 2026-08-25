// lib/features/leaves/data/models/leave_request_model.dart

import '../../../auth/data/models/user_model.dart';
import '../../domain/entities/leave_request.dart';

class LeaveRequestModel extends LeaveRequest {
  const LeaveRequestModel({
    required super.id,
    required super.startDate,
    required super.endDate,
    required super.reason,
    required super.isEmergency,
    required super.status,
    super.description,
    super.typeLabel,
    super.documents,
    super.user,
  });

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    final docs = json['documents'];
    final userJson = json['user'];
    return LeaveRequestModel(
      id: json['id'] as int,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      reason: json['reason'] as String,
      isEmergency: json['is_emergency'] as bool? ?? false,
      status: LeaveStatus.fromApi(json['status'] as String?),
      description: json['description'] as String?,
      typeLabel: json['type_label'] as String?,
      documents: docs is List
          ? docs.map((e) => e.toString()).toList()
          : const [],
      user: userJson is Map<String, dynamic>
          ? UserModel.fromJson(userJson)
          : null,
    );
  }
}
