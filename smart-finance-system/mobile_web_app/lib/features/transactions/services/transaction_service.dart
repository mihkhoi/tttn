import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/transaction_model.dart';

class TransactionService {
  Future<List<TransactionModel>> getTransactions() async {
    try {
      final response = await ApiClient.dio.get('/transactions');

      final List data = response.data as List;

      return data.map((item) => TransactionModel.fromJson(item)).toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<TransactionModel> createTransaction({
    required num amount,
    required String description,
    required String transactionDate,
    required int categoryId,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/transactions',
        data: {
          'amount': amount,
          'description': description,
          'transactionDate': transactionDate,
          'categoryId': categoryId,
        },
      );

      return TransactionModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<TransactionModel> updateTransaction({
    required int id,
    required num amount,
    required String description,
    required String transactionDate,
    required int categoryId,
  }) async {
    try {
      final response = await ApiClient.dio.put(
        '/transactions/$id',
        data: {
          'amount': amount,
          'description': description,
          'transactionDate': transactionDate,
          'categoryId': categoryId,
        },
      );

      return TransactionModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<void> deleteTransaction(int id) async {
    try {
      await ApiClient.dio.delete('/transactions/$id');
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  String _getErrorMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      if (data['message'] != null) {
        return data['message'].toString();
      }

      if (data['validationErrors'] != null) {
        return data['validationErrors'].toString();
      }
    }

    return 'Cannot process transaction request';
  }
}
