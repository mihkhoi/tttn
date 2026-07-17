class DailySpending {
  final DateTime date;
  final double totalAmount;
  final int count;

  DailySpending({
    required this.date,
    required this.totalAmount,
    required this.count,
  });

  factory DailySpending.fromJson(Map<String, dynamic> json) {
    return DailySpending(
      date: DateTime.parse(json['date'] as String),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      count: (json['count'] as num).toInt(),
    );
  }
}
