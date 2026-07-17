import 'package:flutter/material.dart';
import 'package:mobile_web_app/shared/themes/app_theme.dart';

class CalendarHeatmapWidget extends StatelessWidget {
  final Map<String, int> dailyTotals;
  final int year;
  final int month;

  const CalendarHeatmapWidget({
    super.key,
    required this.dailyTotals,
    required this.year,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    final startWeekday = firstDay.weekday % 7;
    final totalDays = lastDay.day;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chi tiêu theo ngày - Tháng $month/$year',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: startWeekday + totalDays,
          itemBuilder: (_, index) {
            if (index < startWeekday) {
              return const SizedBox(width: 32, height: 32);
            }
            final day = index - startWeekday + 1;
            final key = '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
            final amount = dailyTotals[key] ?? 0;
            return _DayCell(day: day, amount: amount);
          },
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final int amount;

  const _DayCell({required this.day, required this.amount});

  @override
  Widget build(BuildContext context) {
    Color color;
    if (amount == 0) {
      color = AppColors.surfaceVariant;
    } else if (amount < 100000) {
      color = Colors.green.shade100;
    } else if (amount < 500000) {
      color = Colors.orange.shade200;
    } else {
      color = Colors.red.shade300;
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Text(
        day.toString(),
        style: TextStyle(
          fontSize: 10,
          color: amount > 0 ? Colors.white : AppColors.textSecondary,
          fontWeight: amount > 0 ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
