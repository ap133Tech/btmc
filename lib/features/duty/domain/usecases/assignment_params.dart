import 'package:equatable/equatable.dart';

class AssignmentParams extends Equatable {
  const AssignmentParams({
    this.scope = 'all',
    this.date,
    this.startDate,
    this.endDate,
    this.status,
    this.page,
    this.perPage,
  });

  final String scope;
  final String? date;
  final String? startDate;
  final String? endDate;
  final String? status;
  final int? page;
  final int? perPage;

  Map<String, dynamic> toJson() {
    return {
      'scope': scope,
      if (date != null) 'date': date,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (status != null) 'status': status,
      if (page != null) 'page': page,
      if (perPage != null) 'per_page': perPage,
    };
  }

  @override
  List<Object?> get props => [
    scope,
    date,
    startDate,
    endDate,
    status,
    page,
    perPage,
  ];
}
