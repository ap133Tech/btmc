// lib/features/duty/data/datasources/duty_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/domain/pagination_meta.dart';
import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../../domain/entities/paginated_assignments.dart';
import '../../domain/usecases/assignment_params.dart';
import '../models/assignment_model.dart';

abstract class DutyRemoteDataSource {
  Future<PaginatedAssignments> getAssignments(AssignmentParams params);
}

@Injectable(as: DutyRemoteDataSource)
class DutyRemoteDataSourceImpl implements DutyRemoteDataSource {
  const DutyRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PaginatedAssignments> getAssignments(AssignmentParams params) async {
    try {
      final response = await _dio.get(
        '/assignments',
        queryParameters: params.toJson(),
      );
      final assignments =
          extractList(response.data, keys: const ['assignments'])
              .map((e) => AssignmentModel.fromJson(e as Map<String, dynamic>))
              .toList();

      PaginationMeta? meta;
      if (response.data is Map && (response.data as Map).containsKey('meta')) {
        meta = PaginationMeta.fromJson(
          response.data['meta'] as Map<String, dynamic>,
        );
      }

      return PaginatedAssignments(assignments: assignments, meta: meta);
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
