import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/category_statistic.dart';
import '../models/dashboard_summary.dart';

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

  String _getErrorMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'].toString();
    }

    return 'Cannot load dashboard data';
  }
}
