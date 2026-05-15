class DashboardSummary {
  final int year;
  final int month;
  final num totalIncome;
  final num totalExpense;
  final num balance;
  final int totalTransactions;

  DashboardSummary({
    required this.year,
    required this.month,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.totalTransactions,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      year: json['year'] ?? 0,
      month: json['month'] ?? 0,
      totalIncome: json['totalIncome'] ?? 0,
      totalExpense: json['totalExpense'] ?? 0,
      balance: json['balance'] ?? 0,
      totalTransactions: json['totalTransactions'] ?? 0,
    );
  }
}
