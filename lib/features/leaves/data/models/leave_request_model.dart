// lib/features/leaves/data/models/leave_request_model.dart

import '../../domain/entities/leave_request.dart';

class LeaveRequestModel extends LeaveRequest {
  const LeaveRequestModel({
    required super.id,
    required super.startDate,
    required super.endDate,
    required super.reason,
    required super.isEmergency,
    required super.status,
    super.documentPath,
  });

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    return LeaveRequestModel(
      id: json['id'] as int,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      reason: json['reason'] as String,
      isEmergency: json['is_emergency'] as bool? ?? false,
      status: LeaveStatus.fromApi(json['status'] as String?),
      documentPath: json['document_path'] as String?,
    );
  }
}
