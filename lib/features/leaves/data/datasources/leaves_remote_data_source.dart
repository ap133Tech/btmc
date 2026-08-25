// lib/features/leaves/data/datasources/leaves_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../models/leave_request_model.dart';

abstract class LeavesRemoteDataSource {
  Future<List<LeaveRequestModel>> getLeaves();

  Future<LeaveRequestModel> applyLeave({
    required String startDate,
    required String endDate,
    required String reason,
    required bool isEmergency,
    String? description,
    List<String> documentPaths,
  });
}

@Injectable(as: LeavesRemoteDataSource)
class LeavesRemoteDataSourceImpl implements LeavesRemoteDataSource {
  const LeavesRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<LeaveRequestModel>> getLeaves() async {
    try {
      final response = await _dio.get('/leaves');
      return extractList(response.data, keys: const ['data', 'leaves'])
          .map((e) => LeaveRequestModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<LeaveRequestModel> applyLeave({
    required String startDate,
    required String endDate,
    required String reason,
    required bool isEmergency,
    String? description,
    List<String> documentPaths = const [],
  }) async {
    try {
      // v1.2.0: always multipart; documents are sent as a `documents[]` array.
      // Booleans must be strings in a multipart body for Laravel's validator.
      final form = FormData.fromMap({
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
        'is_emergency': isEmergency ? '1' : '0',
        if (description != null && description.isNotEmpty)
          'description': description,
      });
      for (final path in documentPaths) {
        if (path.isEmpty) continue;
        form.files.add(
          MapEntry(
            'documents[]',
            await MultipartFile.fromFile(path, filename: path.split('/').last),
          ),
        );
      }
      final response = await _dio.post('/leaves', data: form);
      return LeaveRequestModel.fromJson(
        extractObject(response.data, keys: const ['data', 'leave']),
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
