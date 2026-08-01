// lib/features/duty/data/datasources/duty_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../models/assignment_model.dart';

abstract class DutyRemoteDataSource {
  Future<List<AssignmentModel>> getAssignments();
}

@Injectable(as: DutyRemoteDataSource)
class DutyRemoteDataSourceImpl implements DutyRemoteDataSource {
  const DutyRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<AssignmentModel>> getAssignments() async {
    try {
      final response = await _dio.get('/assignments');
      return extractList(response.data, keys: const ['assignments'])
          .map((e) => AssignmentModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
