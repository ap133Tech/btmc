// lib/features/finance/data/datasources/finance_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../models/cash_collection_model.dart';
import '../models/expense_model.dart';
import '../models/expense_type_model.dart';

abstract class FinanceRemoteDataSource {
  Future<List<ExpenseTypeModel>> getExpenseTypes();

  Future<ExpenseModel> submitExpense(Map<String, dynamic> body);

  Future<CashCollectionModel> submitCash(Map<String, dynamic> body);
}

@Injectable(as: FinanceRemoteDataSource)
class FinanceRemoteDataSourceImpl implements FinanceRemoteDataSource {
  const FinanceRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ExpenseTypeModel>> getExpenseTypes() async {
    try {
      final response = await _dio.get('/expense-types');
      return extractList(response.data, keys: const ['expense_types'])
          .map((e) => ExpenseTypeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<ExpenseModel> submitExpense(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post('/finance/expense', data: body);
      return ExpenseModel.fromJson(
        extractObject(response.data, keys: const ['expense']),
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<CashCollectionModel> submitCash(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post('/finance/cash', data: body);
      return CashCollectionModel.fromJson(
        extractObject(response.data, keys: const ['cash_collection']),
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
