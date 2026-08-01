// lib/features/leaves/domain/entities/leave_request.dart

import 'package:equatable/equatable.dart';

enum LeaveStatus {
  pending,
  approved,
  rejected,
  unknown;

  static LeaveStatus fromApi(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'pending':
        return LeaveStatus.pending;
      case 'approved':
        return LeaveStatus.approved;
      case 'rejected':
        return LeaveStatus.rejected;
      default:
        return LeaveStatus.unknown;
    }
  }
}

class LeaveRequest extends Equatable {
  const LeaveRequest({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.isEmergency,
    required this.status,
    this.documentPath,
  });

  final int id;
  final String startDate;
  final String endDate;
  final String reason;
  final bool isEmergency;
  final LeaveStatus status;
  final String? documentPath;

  @override
  List<Object?> get props => [
        id,
        startDate,
        endDate,
        reason,
        isEmergency,
        status,
        documentPath,
      ];
}
