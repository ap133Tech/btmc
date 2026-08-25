import 'package:equatable/equatable.dart';
import '../../../../core/domain/pagination_meta.dart';
import 'assignment.dart';

class PaginatedAssignments extends Equatable {
  const PaginatedAssignments({required this.assignments, this.meta});

  final List<Assignment> assignments;
  final PaginationMeta? meta;

  @override
  List<Object?> get props => [assignments, meta];
}
