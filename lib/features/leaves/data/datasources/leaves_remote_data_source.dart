// lib/features/leaves/data/datasources/leaves_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../models/leave_request_model.dart';

abstract class LeavesRemoteDataSource {
  Future<List<LeaveRequestModel>> getLeaves();

  Future<LeaveRequestModel> applyLeave(Map<String, dynamic> body);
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
  Future<LeaveRequestModel> applyLeave(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post('/leaves', data: body);
      return LeaveRequestModel.fromJson(
        extractObject(response.data, keys: const ['data', 'leave']),
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
