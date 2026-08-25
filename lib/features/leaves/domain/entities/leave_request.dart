// lib/features/leaves/domain/entities/leave_request.dart

import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/user.dart';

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
    this.description,
    this.typeLabel,
    this.documents = const [],
    this.user,
  });

  final int id;
  final String startDate;
  final String endDate;
  final String reason;
  final bool isEmergency;
  final LeaveStatus status;

  /// The user who applied for this leave (v1.2.0).
  final User? user;

  /// Optional free-text description (v1.2.0).
  final String? description;

  /// Human-readable type label: "Emergency" / "Normal" (v1.2.0).
  final String? typeLabel;

  /// Public URLs of attached documents (v1.2.0: multi-file).
  final List<String> documents;

  @override
  List<Object?> get props => [
    id,
    startDate,
    endDate,
    reason,
    isEmergency,
    status,
    description,
    typeLabel,
    documents,
    user,
  ];
}
