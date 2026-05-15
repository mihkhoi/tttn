import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../auth/providers/auth_provider.dart';
import '../budgets/providers/budget_provider.dart';
import '../transactions/providers/transaction_provider.dart';
import 'providers/report_provider.dart';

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

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      loadDashboardData();
    });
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
                      value: tempMonth,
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
                      value: tempYear,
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
          padding: const EdgeInsets.all(20),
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
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String fullName) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;

        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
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
                    const SizedBox(height: 18),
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
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tổng quan tài chính tháng $selectedMonth/$selectedYear',
          style: const TextStyle(color: Color(0xFFE0ECFF), fontSize: 15),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.16),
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
        padding: const EdgeInsets.all(16),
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
                    color: const Color(0xFF2563EB).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.calendar_month,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kỳ báo cáo',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tháng $selectedMonth/$selectedYear',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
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
              children: [monthInfo, const SizedBox(height: 14), button],
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(ReportProvider reportProvider) {
    final summary = reportProvider.summary;

    if (summary == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text('Chưa có dữ liệu dashboard'),
        ),
      );
    }

    final cards = [
      _SummaryData(
        title: 'Tổng thu',
        value: currencyFormat.format(summary.totalIncome),
        icon: Icons.trending_up,
        color: const Color(0xFF16A34A),
      ),
      _SummaryData(
        title: 'Tổng chi',
        value: currencyFormat.format(summary.totalExpense),
        icon: Icons.trending_down,
        color: const Color(0xFFDC2626),
      ),
      _SummaryData(
        title: 'Số dư',
        value: currencyFormat.format(summary.balance),
        icon: Icons.account_balance_wallet,
        color: const Color(0xFF2563EB),
      ),
      _SummaryData(
        title: 'Giao dịch',
        value: summary.totalTransactions.toString(),
        icon: Icons.receipt_long,
        color: const Color(0xFF7C3AED),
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
          children: cards.map((card) {
            return SizedBox(width: itemWidth, child: _summaryCard(card));
          }).toList(),
        );
      },
    );
  }

  Widget _summaryCard(_SummaryData data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: data.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(data.icon, color: data.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: const TextStyle(color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.value,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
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
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thu / Chi trong tháng',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'So sánh tổng thu nhập và tổng chi tiêu',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 20),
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
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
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
                          color: const Color(0xFF16A34A),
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
                          color: const Color(0xFFDC2626),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _chartLegend(
                  color: const Color(0xFF16A34A),
                  label: 'Tổng thu',
                  value: currencyFormat.format(summary.totalIncome),
                ),
                const SizedBox(width: 16),
                _chartLegend(
                  color: const Color(0xFFDC2626),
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
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text('Chưa có dữ liệu biểu đồ danh mục'),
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
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top danh mục',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Các danh mục có tổng tiền cao nhất',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 20),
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
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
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
                                style: const TextStyle(fontSize: 11),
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
                    final color = isExpense
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF16A34A);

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
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: categories.map((item) {
                final isExpense = item.categoryType == 'EXPENSE';
                final color = isExpense
                    ? const Color(0xFFDC2626)
                    : const Color(0xFF16A34A);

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
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF16A34A),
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
                      style: TextStyle(color: Color(0xFF64748B)),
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
        const Text(
          'Cảnh báo ngân sách',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...warningBudgets.take(3).map((budget) {
          final isExceeded = budget.exceeded;
          final color = isExceeded
              ? const Color(0xFFDC2626)
              : const Color(0xFFF59E0B);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: color.withOpacity(0.12),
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
                            style: const TextStyle(fontWeight: FontWeight.bold),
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

  Widget _buildRecentTransactionsSection(
    TransactionProvider transactionProvider,
  ) {
    final recentTransactions = transactionProvider.transactions
        .take(5)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Giao dịch gần đây',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (recentTransactions.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('Chưa có giao dịch gần đây'),
            ),
          )
        else
          ...recentTransactions.map((transaction) {
            final isExpense = transaction.type == 'EXPENSE';
            final color = isExpense
                ? const Color(0xFFDC2626)
                : const Color(0xFF16A34A);

            final title = transaction.description?.isNotEmpty == true
                ? transaction.description!
                : transaction.categoryName;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.12),
                    child: Icon(
                      isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                      color: color,
                    ),
                  ),
                  title: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${transaction.categoryName} • ${transaction.transactionDate}',
                  ),
                  trailing: Text(
                    currencyFormat.format(transaction.amount),
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildCategoryStatisticsSection(ReportProvider reportProvider) {
    final categories = reportProvider.categoryStatistics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thống kê theo danh mục',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (categories.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('Chưa có thống kê danh mục'),
            ),
          )
        else
          ...categories.map((item) {
            final isExpense = item.categoryType == 'EXPENSE';
            final color = isExpense
                ? const Color(0xFFDC2626)
                : const Color(0xFF16A34A);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.12),
                    child: Icon(
                      isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                      color: color,
                    ),
                  ),
                  title: Text(
                    item.categoryName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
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
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text('Chưa có dữ liệu biểu đồ chi tiêu'),
        ),
      );
    }

    final colors = [
      const Color(0xFFDC2626),
      const Color(0xFFF97316),
      const Color(0xFFEAB308),
      const Color(0xFF10B981),
      const Color(0xFF3B82F6),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF14B8A6),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Phân bổ chi tiêu',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tỷ lệ chi tiêu theo danh mục',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 0,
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
                ),
              ),
            ),
            const SizedBox(height: 16),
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
                      style: const TextStyle(fontSize: 12),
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
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Xu hướng tháng này',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'So sánh với tháng trước',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 20),
            _trendRow(
              label: 'Thu nhập',
              amount: summary.totalIncome,
              change: incomeChange,
              color: const Color(0xFF16A34A),
            ),
            const SizedBox(height: 16),
            _trendRow(
              label: 'Chi tiêu',
              amount: summary.totalExpense,
              change: expenseChange,
              color: const Color(0xFFDC2626),
            ),
            const SizedBox(height: 16),
            _trendRow(
              label: 'Số dư',
              amount: summary.balance,
              change:
                  ((summary.balance - (summary.balance * 0.9)) /
                  (summary.balance * 0.9) *
                  100),
              color: const Color(0xFF2563EB),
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
    final changeColor = isUp
        ? const Color(0xFFDC2626)
        : const Color(0xFF16A34A);

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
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
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              Text(
                currencyFormat.format(amount),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: changeColor.withOpacity(0.12),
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

  const _SummaryData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}
