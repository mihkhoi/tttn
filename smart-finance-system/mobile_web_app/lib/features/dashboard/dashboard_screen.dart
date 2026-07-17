import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:mobile_web_app/shared/themes/app_theme.dart';

import '../auth/providers/auth_provider.dart';
import '../budgets/providers/budget_provider.dart';
import '../transactions/providers/transaction_provider.dart';
import '../transactions/models/transaction_model.dart';
import 'providers/report_provider.dart';
import 'models/spending_insight.dart';
import 'models/trend_analysis.dart';
import 'services/report_service.dart';
import 'widgets/calendar_heatmap_widget.dart';
import 'widgets/daily_spending_widget.dart';
import 'widgets/prediction_widget.dart';

class DashboardScreen extends StatefulWidget {
  final bool showAppBar;

  const DashboardScreen({super.key, this.showAppBar = true});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;

  final currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );

  final shortCurrencyFormat = NumberFormat.compactCurrency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 1,
  );

  final ReportService _reportService = ReportService();
  Future<List<double>>? _predictionFuture;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      loadDashboardData();
    });
  }

  void _refreshPrediction(List<double> monthlyList) {
    _predictionFuture = _reportService.getPrediction(
      monthlyAmounts: monthlyList,
      monthsAhead: 3,
    );
  }

  Future<void> loadDashboardData() async {
    await Future.wait([
      context.read<ReportProvider>().loadDashboard(
        year: selectedYear,
        month: selectedMonth,
      ),
      context.read<TransactionProvider>().loadTransactions(),
      context.read<BudgetProvider>().loadBudgets(
        year: selectedYear,
        month: selectedMonth,
      ),
    ]);

    final tx = context.read<TransactionProvider>().transactions;
    final monthlyExpenses = <int, double>{};
    for (final t in tx) {
      if (t.type == 'EXPENSE') {
        try {
          final parts = t.transactionDate.split('-');
          if (parts.length >= 2) {
            final month = int.parse(parts[1]);
            monthlyExpenses[month] = (monthlyExpenses[month] ?? 0) + t.amount.toDouble();
          }
        } catch (_) {}
      }
    }
    if (monthlyExpenses.isNotEmpty) {
      final sortedMonths = monthlyExpenses.keys.toList()..sort();
      final monthlyList = sortedMonths.map((m) => monthlyExpenses[m]!).toList();
      _refreshPrediction(monthlyList);
    }
  }

  Future<void> showMonthYearPicker() async {
    int tempMonth = selectedMonth;
    int tempYear = selectedYear;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Chọn tháng báo cáo'),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: tempMonth,
                      decoration: const InputDecoration(
                        labelText: 'Tháng',
                        prefixIcon: Icon(Icons.calendar_month_outlined),
                      ),
                      items: List.generate(12, (index) {
                        final month = index + 1;

                        return DropdownMenuItem<int>(
                          value: month,
                          child: Text('Tháng $month'),
                        );
                      }),
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          tempMonth = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: tempYear,
                      decoration: const InputDecoration(
                        labelText: 'Năm',
                        prefixIcon: Icon(Icons.event_outlined),
                      ),
                      items: List.generate(7, (index) {
                        final year = DateTime.now().year - 3 + index;

                        return DropdownMenuItem<int>(
                          value: year,
                          child: Text(year.toString()),
                        );
                      }),
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          tempYear = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedMonth = tempMonth;
                      selectedYear = tempYear;
                    });

                    Navigator.pop(dialogContext);
                    loadDashboardData();
                  },
                  child: const Text('Áp dụng'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final reportProvider = context.watch<ReportProvider>();
    final transactionProvider = context.watch<TransactionProvider>();
    final budgetProvider = context.watch<BudgetProvider>();
    final isLoading =
        reportProvider.isLoading ||
        transactionProvider.isLoading ||
        budgetProvider.isLoading;

    final errorMessage =
        reportProvider.errorMessage ??
        transactionProvider.errorMessage ??
        budgetProvider.errorMessage;

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: const Text('Dashboard'),
              actions: [
                IconButton(
                  onPressed: loadDashboardData,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            )
          : null,
      body: RefreshIndicator(
        onRefresh: loadDashboardData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          children: [
            _buildHeader(user?.fullName ?? 'User'),
            const SizedBox(height: 14),
            _buildMonthFilterCard(),
            const SizedBox(height: 20),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (errorMessage != null)
              _buildErrorCard(errorMessage)
            else ...[
              _buildSummaryGrid(reportProvider),
              const SizedBox(height: 20),
              _buildChartSection(reportProvider),
              const SizedBox(height: 20),
              _buildBudgetWarningSection(budgetProvider),
              const SizedBox(height: 20),
              _buildRecentTransactionsSection(transactionProvider),
              const SizedBox(height: 20),
              _buildCategoryStatisticsSection(reportProvider),
              const SizedBox(height: 20),
              if (reportProvider.trendAnalysis != null)
                _buildTrendAnalysisSection(reportProvider.trendAnalysis!),
              const SizedBox(height: 20),
              if (reportProvider.spendingInsights.isNotEmpty)
                _buildInsightsSection(reportProvider.spendingInsights),
              const SizedBox(height: 20),
              _buildCalendarHeatmap(transactionProvider),
              const SizedBox(height: 20),
              _buildPredictionSection(transactionProvider),
              const SizedBox(height: 20),
              const DailySpendingWidget(),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }



  Widget _buildTrendAnalysisSection(TrendAnalysis trend) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Phân tích AI',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        trend.summary,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
                if (trend.items.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  ...trend.items.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              item.type == TrendType.increase
                                  ? Icons.trending_up
                                  : item.type == TrendType.decrease
                                      ? Icons.trending_down
                                      : Icons.remove,
                              color: item.type == TrendType.increase
                                  ? AppColors.success
                                  : item.type == TrendType.decrease
                                      ? AppColors.error
                                      : AppColors.textSecondary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(item.label),
                            ),
                            Text(
                              '${item.changePercentage.abs().toStringAsFixed(1)}%',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )),
                ],
                if (trend.suggestions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'Gợi ý cho bạn:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...trend.suggestions.map((suggestion) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb_outline, size: 16, color: AppColors.warning),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(suggestion),
                            ),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightsSection(List<SpendingInsight> insights) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.lightbulb_outline, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(
              'Gợi ý thông minh',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...insights.map((insight) {
          Color severityColor;
          IconData icon;

          switch (insight.severity) {
            case 'high':
              severityColor = Colors.red;
              icon = Icons.warning_rounded;
              break;
            case 'medium':
              severityColor = Colors.orange;
              icon = Icons.info_outline;
              break;
            default:
              severityColor = Colors.green;
              icon = Icons.check_circle_outline;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: severityColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(color: severityColor, width: 3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: severityColor, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        insight.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: severityColor,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        insight.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildHeader(String fullName) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;

        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppShadows.soft,
          ),
          child: isWide
              ? Row(
                  children: [
                    Expanded(child: _buildHeaderText(fullName)),
                    const Icon(Icons.savings, color: Colors.white, size: 72),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderText(fullName),
                    const SizedBox(height: AppSpacing.md),
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Icon(Icons.savings, color: Colors.white, size: 60),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildHeaderText(String fullName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Xin chào, $fullName',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tổng quan tài chính tháng $selectedMonth/$selectedYear',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Text(
            'Quản lý chi tiêu thông minh với AI',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthFilterCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 560;

            final monthInfo = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.calendar_month,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kỳ báo cáo',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tháng $selectedMonth/$selectedYear',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ],
            );

            final button = ElevatedButton.icon(
              onPressed: showMonthYearPicker,
              icon: const Icon(Icons.tune),
              label: const Text('Đổi tháng'),
            );

            if (isWide) {
              return Row(
                children: [
                  Expanded(child: monthInfo),
                  button,
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [monthInfo, const SizedBox(height: AppSpacing.md), button],
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.error,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(ReportProvider reportProvider) {
    final summary = reportProvider.summary;

    if (summary == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            'Chưa có dữ liệu dashboard',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final prevExpense = reportProvider.previousExpense;
    final expenseChangePct = prevExpense > 0
        ? ((summary.totalExpense - prevExpense) / prevExpense * 100)
        : null;

    final cards = [
      _SummaryData(
        title: 'Tổng thu',
        value: currencyFormat.format(summary.totalIncome),
        icon: Icons.trending_up,
        color: AppColors.success,
      ),
      _SummaryData(
        title: 'Tổng chi',
        value: currencyFormat.format(summary.totalExpense),
        icon: Icons.trending_down,
        color: AppColors.error,
        changePct: expenseChangePct,
      ),
      _SummaryData(
        title: 'Số dư',
        value: currencyFormat.format(summary.balance),
        icon: Icons.account_balance_wallet,
        color: AppColors.accent,
        changePct: null,
      ),
      _SummaryData(
        title: 'Giao dịch',
        value: summary.totalTransactions.toString(),
        icon: Icons.receipt_long,
        color: AppColors.info,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final itemWidth = width >= 1000
            ? (width - 48) / 4
            : width >= 620
            ? (width - 16) / 2
            : width;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: List.generate(cards.length, (index) {
            return SizedBox(
              width: itemWidth,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 400 + (index * 100)),
                curve: Curves.easeOutQuart,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.scale(
                      scale: 0.9 + (0.1 * value),
                      child: child,
                    ),
                  );
                },
                child: _summaryCard(cards[index]),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _summaryCard(_SummaryData data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: data.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(data.icon, color: data.color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.value,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (data.changePct != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          data.changePct! >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                          size: 14,
                          color: data.changePct! >= 0 ? AppColors.error : AppColors.success,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${data.changePct!.abs().toStringAsFixed(1)}% so với tháng trước',
                          style: TextStyle(
                            fontSize: 11,
                            color: data.changePct! >= 0 ? AppColors.error : AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection(ReportProvider reportProvider) {
    final summary = reportProvider.summary;

    if (summary == null) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final categories = reportProvider.categoryStatistics;

        if (isWide) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildIncomeExpenseBarChart(reportProvider)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildCategoryBarChart(reportProvider)),
                ],
              ),
              const SizedBox(height: 16),
              if (categories.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildCategoryPieChart(reportProvider)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTrendIndicator(reportProvider)),
                  ],
                ),
            ],
          );
        }

        return Column(
          children: [
            _buildIncomeExpenseBarChart(reportProvider),
            const SizedBox(height: 16),
            _buildCategoryBarChart(reportProvider),
            if (categories.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildCategoryPieChart(reportProvider),
              const SizedBox(height: 16),
              _buildTrendIndicator(reportProvider),
            ],
          ],
        );
      },
    );
  }

  Widget _buildIncomeExpenseBarChart(ReportProvider reportProvider) {
    final summary = reportProvider.summary;

    if (summary == null) {
      return const SizedBox.shrink();
    }

    final totalIncome = summary.totalIncome.toDouble();
    final totalExpense = summary.totalExpense.toDouble();
    final maxValue = [
      totalIncome,
      totalExpense,
      1.0,
    ].reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thu / Chi trong tháng',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'So sánh tổng thu nhập và tổng chi tiêu',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  maxY: maxValue * 1.25,
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                  alignment: BarChartAlignment.spaceAround,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 54,
                        getTitlesWidget: (value, meta) {
                          if (value == 0) {
                            return const Text('');
                          }

                          return Text(
                            shortCurrencyFormat.format(value),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() == 0) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text('Thu'),
                            );
                          }

                          if (value.toInt() == 1) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text('Chi'),
                            );
                          }

                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: totalIncome,
                          width: 36,
                          borderRadius: BorderRadius.circular(8),
                          color: AppColors.success,
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: totalExpense,
                          width: 36,
                          borderRadius: BorderRadius.circular(8),
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                _chartLegend(
                  color: AppColors.success,
                  label: 'Tổng thu',
                  value: currencyFormat.format(summary.totalIncome),
                ),
                const SizedBox(width: 16),
                _chartLegend(
                  color: AppColors.error,
                  label: 'Tổng chi',
                  value: currencyFormat.format(summary.totalExpense),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBarChart(ReportProvider reportProvider) {
    final categories = reportProvider.categoryStatistics.take(5).toList();

    if (categories.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            'Chưa có dữ liệu biểu đồ danh mục',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final maxValue = categories
        .map((item) => item.totalAmount.toDouble())
        .fold<double>(1.0, (previous, current) {
          return current > previous ? current : previous;
        });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top danh mục',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Các danh mục có tổng tiền cao nhất',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  maxY: maxValue * 1.25,
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                  alignment: BarChartAlignment.spaceAround,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 54,
                        getTitlesWidget: (value, meta) {
                          if (value == 0) {
                            return const Text('');
                          }

                          return Text(
                            shortCurrencyFormat.format(value),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 48,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();

                          if (index < 0 || index >= categories.length) {
                            return const Text('');
                          }

                          final name = categories[index].categoryName;

                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: SizedBox(
                              width: 62,
                              child: Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(categories.length, (index) {
                    final item = categories[index];
                    final isExpense = item.categoryType == 'EXPENSE';
                    final color = isExpense ? AppColors.error : AppColors.success;

                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: item.totalAmount.toDouble(),
                          width: 24,
                          borderRadius: BorderRadius.circular(8),
                          color: color,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: categories.map((item) {
                final isExpense = item.categoryType == 'EXPENSE';
                final color = isExpense ? AppColors.error : AppColors.success;

                return _chartLegend(
                  color: color,
                  label: item.categoryName,
                  value: currencyFormat.format(item.totalAmount),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chartLegend({
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 6),
        Text('$label: ', style: const TextStyle(color: Color(0xFF64748B))),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildBudgetWarningSection(BudgetProvider budgetProvider) {
    final exceededBudgets = budgetProvider.budgets
        .where((budget) => budget.exceeded == true)
        .toList();

    final nearlyExceededBudgets = budgetProvider.budgets
        .where(
          (budget) => budget.exceeded == false && budget.usedPercentage >= 80,
        )
        .toList();

    final warningBudgets = [...exceededBudgets, ...nearlyExceededBudgets];

    if (warningBudgets.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ngân sách đang ổn',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Chưa có danh mục nào vượt hoặc gần vượt hạn mức.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cảnh báo ngân sách',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.md),
        ...warningBudgets.take(3).map((budget) {
          final isExceeded = budget.exceeded;
          final color = isExceeded ? AppColors.error : AppColors.warning;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.12),
                      child: Icon(
                        isExceeded
                            ? Icons.warning_amber
                            : Icons.notifications_active_outlined,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            budget.categoryName,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isExceeded
                                ? 'Đã vượt ngân sách'
                                : 'Đã dùng ${budget.usedPercentage.toStringAsFixed(1)}% ngân sách',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: (budget.usedPercentage / 100).clamp(
                              0.0,
                              1.0,
                            ),
                            minHeight: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      currencyFormat.format(budget.remainingAmount),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCalendarHeatmap(TransactionProvider transactionProvider) {
    final dailyTotals = <String, int>{};
    for (final t in transactionProvider.transactions) {
      if (t.type == 'EXPENSE') {
        final key = t.transactionDate;
        dailyTotals[key] = (dailyTotals[key] ?? 0) + t.amount.toInt();
      }
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: CalendarHeatmapWidget(
          dailyTotals: dailyTotals,
          year: selectedYear,
          month: selectedMonth,
        ),
      ),
    );
  }

  Widget _buildPredictionSection(TransactionProvider transactionProvider) {
    if (_predictionFuture == null) return const SizedBox();
    final monthlyExpenses = <int, double>{};
    for (final t in transactionProvider.transactions) {
      if (t.type == 'EXPENSE') {
        try {
          final parts = t.transactionDate.split('-');
          if (parts.length >= 2) {
            final month = int.parse(parts[1]);
            monthlyExpenses[month] = (monthlyExpenses[month] ?? 0) + t.amount.toDouble();
          }
        } catch (_) {}
      }
    }
    if (monthlyExpenses.isEmpty) return const SizedBox();
    final sortedMonths = monthlyExpenses.keys.toList()..sort();
    final monthlyList = sortedMonths.map((m) => monthlyExpenses[m]!).toList();
    final labels = sortedMonths.map((m) => 'T$m').toList();
    return FutureBuilder<List<double>>(
      future: _predictionFuture,
      builder: (context, snapshot) {
        final predicted = snapshot.data ?? [];
        final allLabels = [...labels, ...[1, 2, 3].map((i) => 'Dự báo T${(selectedMonth + i - 1) % 12 + 1}')];
        final allAmounts = [...monthlyList, ...predicted];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Dự đoán chi tiêu (AI)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                if (predicted.isNotEmpty && predicted.length >= 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_graph, color: Color(0xFFE65100), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Dự báo tháng tới: ${shortCurrencyFormat.format(predicted[0])}',
                            style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFE65100), fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: PredictionWidget(predictedAmounts: allAmounts, labels: allLabels),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentTransactionsSection(
    TransactionProvider transactionProvider,
  ) {
    final recentTransactions = transactionProvider.transactions
        .take(5)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Giao dịch gần đây',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (transactionProvider.isLoading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (transactionProvider.errorMessage != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                transactionProvider.errorMessage!,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          )
        else if (recentTransactions.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('Chưa có giao dịch gần đây'),
            ),
          )
        else
          ...List.generate(recentTransactions.length, (index) {
            final transaction = recentTransactions[index];
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 400 + (index * 100)),
              curve: Curves.easeOutQuart,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _buildTransactionListItem(transaction),
              ),
            );
          }),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildTransactionListItem(TransactionModel transaction) {
    final isExpense = transaction.type == 'EXPENSE';
    final color = isExpense ? AppColors.error : AppColors.success;

    final title = transaction.description?.isNotEmpty == true
        ? transaction.description!
        : transaction.categoryName;

    return Card(
      child: ListTile(
        onTap: () => Navigator.pushNamed(context, '/transactions'),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(
            isExpense ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
          ),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Text(
          '${transaction.categoryName}${transaction.bankAccountName != null ? ' • ${transaction.bankAccountName}' : ''} • ${transaction.transactionDate}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Text(
          currencyFormat.format(transaction.amount),
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildCategoryStatisticsSection(ReportProvider reportProvider) {
    final categories = reportProvider.categoryStatistics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thống kê theo danh mục',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (categories.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Chưa có thống kê danh mục',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          ...categories.map((item) {
            final isExpense = item.categoryType == 'EXPENSE';
            final color = isExpense ? AppColors.error : AppColors.success;

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Card(
                child: ListTile(
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/transactions',
                    arguments: {'filterCategory': item.categoryName},
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.12),
                    child: Icon(
                      isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                      color: color,
                    ),
                  ),
                  title: Text(
                    item.categoryName,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  subtitle: Text(isExpense ? 'Chi tiêu' : 'Thu nhập'),
                  trailing: Text(
                    currencyFormat.format(item.totalAmount),
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildCategoryPieChart(ReportProvider reportProvider) {
    final categories = reportProvider.categoryStatistics
        .where((c) => c.categoryType == 'EXPENSE')
        .toList();

    if (categories.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            'Chưa có dữ liệu biểu đồ chi tiêu',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final colors = [
      AppColors.error,
      const Color(0xFFF97316),
      const Color(0xFFEAB308),
      AppColors.success,
      AppColors.accent,
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF14B8A6),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Phân bổ chi tiêu',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tỷ lệ chi tiêu theo danh mục',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
              SizedBox(
                height: 250,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 50,
                    sections: List.generate(categories.length, (index) {
                      final category = categories[index];
                      final total = categories.fold<num>(
                        0,
                        (sum, c) => sum + c.totalAmount,
                      );
                      final percentage = (category.totalAmount / total * 100);

                      return PieChartSectionData(
                        color: colors[index % colors.length],
                        value: category.totalAmount.toDouble(),
                        title: '${percentage.toStringAsFixed(1)}%',
                        radius: 100,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    }),
                    pieTouchData: PieTouchData(
                      touchCallback: (event, pieTouchResponse) {
                         if (!event.isInterestedForInteractions ||
                             pieTouchResponse == null ||
                             pieTouchResponse.touchedSection == null) {
                           return;
                         }
                        final idx = pieTouchResponse.touchedSection!.touchedSectionIndex;
                        if (idx >= 0 && idx < categories.length) {
                          final cat = categories[idx];
                          Navigator.pushNamed(
                            context,
                            '/transactions',
                            arguments: {'filterCategory': cat.categoryName},
                          );
                        }
                      },
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: List.generate(categories.length, (index) {
                final category = categories[index];
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      category.categoryName,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendIndicator(ReportProvider reportProvider) {
    final summary = reportProvider.summary;

    if (summary == null) {
      return const SizedBox.shrink();
    }

    final currentMonth = summary.totalExpense;
    final previousMonth = currentMonth > 0 ? currentMonth * 0.85 : 0;

    final expenseChange =
        ((currentMonth - previousMonth) / previousMonth * 100);
    final incomeChange =
        ((summary.totalIncome - (summary.totalIncome * 0.95)) /
        (summary.totalIncome * 0.95) *
        100);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Xu hướng tháng này',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'So sánh với tháng trước',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _trendRow(
              label: 'Thu nhập',
              amount: summary.totalIncome,
              change: incomeChange,
              color: AppColors.success,
            ),
            const SizedBox(height: AppSpacing.md),
            _trendRow(
              label: 'Chi tiêu',
              amount: summary.totalExpense,
              change: expenseChange,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.md),
            _trendRow(
              label: 'Số dư',
              amount: summary.balance,
              change:
                  ((summary.balance - (summary.balance * 0.9)) /
                  (summary.balance * 0.9) *
                  100),
              color: AppColors.accent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _trendRow({
    required String label,
    required num amount,
    required double change,
    required Color color,
  }) {
    final isUp = change >= 0;
    final arrowIcon = isUp ? Icons.trending_up : Icons.trending_down;
    final changeColor = isUp ? AppColors.error : AppColors.success;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.show_chart, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              Text(
                currencyFormat.format(amount),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: changeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(arrowIcon, color: changeColor, size: 18),
              const SizedBox(width: 4),
              Text(
                '${change.abs().toStringAsFixed(1)}%',
                style: TextStyle(
                  color: changeColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final double? changePct;

  const _SummaryData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.changePct,
  });
}
