import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/recurring_transaction_model.dart';

class RecurringService {
  Future<List<RecurringTransactionModel>> getAll() async {
    try {
      final response = await ApiClient.dio.get('/recurring-transactions');

      final List data = response.data as List;

      return data.map((item) => RecurringTransactionModel.fromJson(item)).toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<RecurringTransactionModel> create({
    required num amount,
    String? description,
    required String frequency,
    required String nextDate,
    String? endDate,
    required int categoryId,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/recurring-transactions',
        data: {
          'amount': amount,
          'description': description,
          'frequency': frequency,
          'nextDate': nextDate,
          'endDate': endDate,
          'categoryId': categoryId,
        },
      );

      return RecurringTransactionModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<RecurringTransactionModel> update({
    required int id,
    required num amount,
    String? description,
    required String frequency,
    required String nextDate,
    String? endDate,
    required int categoryId,
  }) async {
    try {
      final response = await ApiClient.dio.put(
        '/recurring-transactions/$id',
        data: {
          'amount': amount,
          'description': description,
          'frequency': frequency,
          'nextDate': nextDate,
          'endDate': endDate,
          'categoryId': categoryId,
        },
      );

      return RecurringTransactionModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<RecurringTransactionModel> toggleActive(int id) async {
    try {
      final response =
          await ApiClient.dio.patch('/recurring-transactions/$id/toggle');

      return RecurringTransactionModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<void> delete(int id) async {
    try {
      await ApiClient.dio.delete('/recurring-transactions/$id');
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<Map<String, dynamic>> processNow() async {
    try {
      final response = await ApiClient.dio.post('/recurring-transactions/process-now');
      return response.data as Map<String, dynamic>;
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

    return 'Cannot process recurring transaction request';
  }
}
