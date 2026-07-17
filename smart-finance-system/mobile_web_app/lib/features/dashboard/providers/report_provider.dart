import 'package:flutter/material.dart';
import '../models/category_statistic.dart';
import '../models/dashboard_summary.dart';
import '../models/daily_spending.dart';
import '../models/spending_insight.dart';
import '../models/trend_analysis.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _reportService = ReportService();

  bool isLoading = false;
  String? errorMessage;

  DashboardSummary? summary;
  List<CategoryStatistic> categoryStatistics = [];
  TrendAnalysis? trendAnalysis;
  List<SpendingInsight> spendingInsights = [];
  List<DailySpending> dailySpending = [];
  double previousExpense = 0;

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

      final loadedTrendAnalysis = await _reportService.getTrendAnalysis(
        year: year,
        month: month,
      );

      summary = loadedSummary;
      categoryStatistics = loadedCategoryStatistics;
      trendAnalysis = loadedTrendAnalysis;

      final previousMonth = month == 1 ? 12 : month - 1;
      final previousYear = month == 1 ? year - 1 : year;

      DashboardSummary? previousSummary;
      try {
        previousSummary = await _reportService.getDashboardSummary(
          year: previousYear,
          month: previousMonth,
        );
      } catch (_) {}
      previousExpense = previousSummary?.totalExpense.toDouble() ?? 0;

      List<Map<String, dynamic>> insightCategories = [];
      try {
        final prevCategories = await _reportService.getCategoryStatistics(
          year: previousYear,
          month: previousMonth,
        );
        insightCategories = loadedCategoryStatistics.map((cat) {
          final prevCat = prevCategories.cast<CategoryStatistic?>()
              .firstWhere(
                (pc) => pc?.categoryName == cat.categoryName,
                orElse: () => null,
              );
          return {
            'categoryName': cat.categoryName,
            'currentAmount': cat.totalAmount.toDouble(),
            'previousAmount': prevCat?.totalAmount.toDouble() ?? 0,
            'averageSpending': cat.totalAmount.toDouble(),
          };
        }).toList();
      } catch (_) {
        insightCategories = loadedCategoryStatistics
            .map((cat) => {
                  'categoryName': cat.categoryName,
                  'currentAmount': cat.totalAmount.toDouble(),
                  'previousAmount': 0,
                  'averageSpending': cat.totalAmount.toDouble(),
                })
            .toList();
      }

      final insights = await _reportService.getSpendingInsights(
        totalIncome: loadedSummary.totalIncome.toDouble(),
        totalExpense: loadedSummary.totalExpense.toDouble(),
        previousTotalExpense:
            previousSummary?.totalExpense.toDouble() ?? 0,
        categories: insightCategories,
      );

      spendingInsights = insights;

      try {
        dailySpending = await _reportService.getDailySpending(year: year, month: month);
      } catch (_) {
        dailySpending = [];
      }

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }
}
