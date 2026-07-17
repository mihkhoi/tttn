import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/category_statistic.dart';
import '../models/dashboard_summary.dart';
import '../models/daily_spending.dart';
import '../models/spending_insight.dart';
import '../models/trend_analysis.dart';

class ReportService {
  Future<DashboardSummary> getDashboardSummary({
    required int year,
    required int month,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        '/reports/dashboard',
        queryParameters: {'year': year, 'month': month},
      );

      return DashboardSummary.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<List<CategoryStatistic>> getCategoryStatistics({
    required int year,
    required int month,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        '/reports/categories',
        queryParameters: {'year': year, 'month': month},
      );

      final List data = response.data as List;

      return data.map((item) => CategoryStatistic.fromJson(item)).toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<List<DailySpending>> getDailySpending({
    required int year,
    required int month,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        '/reports/daily-spending',
        queryParameters: {'year': year, 'month': month},
      );

      final List data = response.data as List;
      return data.map((item) => DailySpending.fromJson(item)).toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<TrendAnalysis> getTrendAnalysis({
    required int year,
    required int month,
  }) async {
    try {
      final response = await ApiClient.dio.get(
        '/reports/trends',
        queryParameters: {'year': year, 'month': month},
      );

      return TrendAnalysis.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<List<SpendingInsight>> getSpendingInsights({
    required double totalIncome,
    required double totalExpense,
    required double previousTotalExpense,
    required List<Map<String, dynamic>> categories,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/ai/spending-insights',
        data: {
          'totalIncome': totalIncome,
          'totalExpense': totalExpense,
          'previousTotalExpense': previousTotalExpense,
          'categories': categories,
        },
      );

      final insights = response.data['insights'] as List?;
      if (insights == null) return [];

      return insights.cast<Map<String, dynamic>>().map((e) => SpendingInsight.fromJson(e)).toList();
    } on DioException {
      return [];
    }
  }

  Future<List<double>> getPrediction({
    required List<double> monthlyAmounts,
    int monthsAhead = 3,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/ai/predict-spending',
        data: {
          'monthlyAmounts': monthlyAmounts,
          'monthsAhead': monthsAhead,
        },
      );

      final amounts = response.data['predictedAmounts'] as List?;
      if (amounts == null) return [];
      return amounts.cast<double>().toList();
    } on DioException {
      return [];
    }
  }

  String _getErrorMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'].toString();
    }

    return 'Cannot load dashboard data';
  }
}
