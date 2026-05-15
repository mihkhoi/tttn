import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/budget_model.dart';

class BudgetService {
  Future<List<BudgetModel>> getBudgets({
    required int year,
    required int month,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        '/budgets',
        queryParameters: {'year': year, 'month': month},
      );

      final List data = response.data as List;

      return data.map((item) => BudgetModel.fromJson(item)).toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<BudgetModel> createBudget({
    required num limitAmount,
    required int year,
    required int month,
    required int categoryId,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/budgets',
        data: {
          'limitAmount': limitAmount,
          'year': year,
          'month': month,
          'categoryId': categoryId,
        },
      );

      return BudgetModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<BudgetModel> updateBudget({
    required int id,
    required num limitAmount,
    required int year,
    required int month,
    required int categoryId,
  }) async {
    try {
      final response = await ApiClient.dio.put(
        '/budgets/$id',
        data: {
          'limitAmount': limitAmount,
          'year': year,
          'month': month,
          'categoryId': categoryId,
        },
      );

      return BudgetModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<void> deleteBudget(int id) async {
    try {
      await ApiClient.dio.delete('/budgets/$id');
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

    return 'Cannot process budget request';
  }
}
