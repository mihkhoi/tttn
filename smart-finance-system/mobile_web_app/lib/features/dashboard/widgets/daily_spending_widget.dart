import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/report_provider.dart';

class DailySpendingWidget extends StatelessWidget {
  const DailySpendingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ReportProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
        if (provider.dailySpending.isEmpty) return const SizedBox.shrink();

        final maxVal = provider.dailySpending.fold<double>(0, (p, d) => d.totalAmount > p ? d.totalAmount : p) * 1.2;
        final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);

        return Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Chi tiêu theo ngày', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxVal,
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final item = provider.dailySpending[groupIndex];
                            return BarTooltipItem(
                              '${item.date.day}/${item.date.month}: ${currencyFormat.format(item.totalAmount)}',
                              const TextStyle(color: Colors.white, fontSize: 12),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= provider.dailySpending.length) return const SizedBox.shrink();
                              final day = provider.dailySpending[idx].date.day;
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text('$day', style: const TextStyle(fontSize: 9)),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: maxVal / 4),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(provider.dailySpending.length, (i) {
                        final item = provider.dailySpending[i];
                        return BarChartGroupData(x: i, barRods: [
                          BarChartRodData(
                            toY: item.totalAmount,
                            color: Colors.blue.shade400,
                            width: 6,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          ),
                        ]);
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
