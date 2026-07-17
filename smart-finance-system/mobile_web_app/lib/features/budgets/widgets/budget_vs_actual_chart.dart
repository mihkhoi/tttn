import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../budgets/providers/budget_provider.dart';

class BudgetVsActualChart extends StatelessWidget {
  const BudgetVsActualChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BudgetProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
        if (provider.errorMessage != null) return const SizedBox.shrink();
        if (provider.budgets.isEmpty) return const SizedBox.shrink();

        final maxVal = provider.budgets.fold<double>(0, (p, d) {
          final limit = d.limitAmount.toDouble();
          final spent = d.spentAmount.toDouble();
          return p > limit ? p : (limit > spent ? limit : spent);
        }) * 1.2;
        const barWidth = 8.0;

        return Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ngân sách vs Thực tế', style: Theme.of(context).textTheme.titleMedium),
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
                            final item = provider.budgets[groupIndex];
                            final label = rodIndex == 0 ? 'Ngân sách' : 'Thực tế';
                            return BarTooltipItem('${item.categoryName}\n$label: ${rod.toY.toStringAsFixed(0)}đ',
                                const TextStyle(color: Colors.white, fontSize: 12));
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= provider.budgets.length) return const SizedBox.shrink();
                              final name = provider.budgets[idx].categoryName;
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(name.length > 6 ? '${name.substring(0, 6)}..' : name,
                                    style: const TextStyle(fontSize: 9)),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxVal / 4,
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: List.generate(provider.budgets.length, (i) {
                        final item = provider.budgets[i];
                        final limit = item.limitAmount.toDouble();
                        final actual = item.spentAmount.toDouble();
                        return BarChartGroupData(x: i, barRods: [
                          BarChartRodData(
                            toY: limit,
                            color: Colors.blue.shade300,
                            width: barWidth,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                          BarChartRodData(
                            toY: actual,
                            color: actual > limit ? Colors.red.shade400 : Colors.green.shade400,
                            width: barWidth,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ]);
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _legend(Colors.blue.shade300, 'Ngân sách'),
                    const SizedBox(width: 24),
                    _legend(Colors.green.shade400, 'Thực tế'),
                    const SizedBox(width: 24),
                    _legend(Colors.red.shade400, 'Vượt'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
