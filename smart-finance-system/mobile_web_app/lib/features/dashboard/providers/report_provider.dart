import 'package:flutter/material.dart';
import '../models/category_statistic.dart';
import '../models/dashboard_summary.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _reportService = ReportService();

  bool isLoading = false;
  String? errorMessage;

  DashboardSummary? summary;
  List<CategoryStatistic> categoryStatistics = [];

  Future<void> loadDashboard({required int year, required int month}) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final loadedSummary = await _reportService.getDashboardSummary(
        year: year,
        month: month,
      );

      final loadedCategoryStatistics = await _reportService
          .getCategoryStatistics(year: year, month: month);

      summary = loadedSummary;
      categoryStatistics = loadedCategoryStatistics;

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }
}
