// lib/features/reports/data/datasources/reports_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../models/daily_cash_report_model.dart';

abstract class ReportsRemoteDataSource {
  Future<List<DailyCashReportModel>> getDailyCashReports({int? assignmentId});
}

@Injectable(as: ReportsRemoteDataSource)
class ReportsRemoteDataSourceImpl implements ReportsRemoteDataSource {
  const ReportsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<DailyCashReportModel>> getDailyCashReports({
    int? assignmentId,
  }) async {
    try {
      final response = await _dio.get(
        '/daily-cash-reports',
        queryParameters: {'assignment_id': ?assignmentId},
      );
      return extractList(response.data, keys: const ['daily_cash_reports'])
          .map((e) => DailyCashReportModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
