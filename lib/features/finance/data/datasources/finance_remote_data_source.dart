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

  Future<ExpenseModel> updateExpense(int id, Map<String, dynamic> body);

  Future<CashCollectionModel> submitCash(Map<String, dynamic> body);

  Future<CashCollectionModel> updateCash(int id, Map<String, dynamic> body);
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
      dynamic payload = body;

      // If a receipt path is provided, use FormData for multipart upload.
      final receiptPath = body.remove('receipt_path') as String?;
      if (receiptPath != null) {
        payload = FormData.fromMap({
          ...body,
          'receipt': await MultipartFile.fromFile(
            receiptPath,
            filename: receiptPath.split('/').last,
          ),
        });
      }

      final response = await _dio.post('/finance/expense', data: payload);
      return ExpenseModel.fromJson(
        extractObject(response.data, keys: const ['expense']),
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<ExpenseModel> updateExpense(int id, Map<String, dynamic> body) async {
    try {
      dynamic payload = body;
      final receiptPath = body.remove('receipt_path') as String?;

      if (receiptPath != null) {
        payload = FormData.fromMap({
          '_method': 'PUT',
          ...body,
          'receipt': await MultipartFile.fromFile(
            receiptPath,
            filename: receiptPath.split('/').last,
          ),
        });
        final response = await _dio.post('/finance/expense/$id', data: payload);
        return ExpenseModel.fromJson(
          extractObject(response.data, keys: const ['expense']),
        );
      } else {
        final response = await _dio.put('/finance/expense/$id', data: payload);
        return ExpenseModel.fromJson(
          extractObject(response.data, keys: const ['expense']),
        );
      }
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

  @override
  Future<CashCollectionModel> updateCash(
    int id,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.put('/finance/cash/$id', data: body);
      return CashCollectionModel.fromJson(
        extractObject(response.data, keys: const ['cash_collection']),
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
