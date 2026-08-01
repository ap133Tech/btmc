// lib/features/tickets/data/datasources/tickets_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../models/ticket_issuance_model.dart';

abstract class TicketsRemoteDataSource {
  Future<List<TicketIssuanceModel>> getTicketIssuances({int? assignmentId});
}

@Injectable(as: TicketsRemoteDataSource)
class TicketsRemoteDataSourceImpl implements TicketsRemoteDataSource {
  const TicketsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<TicketIssuanceModel>> getTicketIssuances({
    int? assignmentId,
  }) async {
    try {
      final response = await _dio.get(
        '/ticket-issuances',
        queryParameters: {'assignment_id': ?assignmentId},
      );
      return extractList(response.data, keys: const ['ticket_issuances'])
          .map((e) => TicketIssuanceModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
