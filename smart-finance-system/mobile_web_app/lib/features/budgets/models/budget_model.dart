class BudgetModel {
  final int id;

  final num limitAmount;
  final num spentAmount;
  final num remainingAmount;
  final num usedPercentage;
  final bool exceeded;

  final int year;
  final int month;

  final int categoryId;
  final String categoryName;
  final String categoryType;

  final String? createdAt;

  BudgetModel({
    required this.id,
    required this.limitAmount,
    required this.spentAmount,
    required this.remainingAmount,
    required this.usedPercentage,
    required this.exceeded,
    required this.year,
    required this.month,
    required this.categoryId,
    required this.categoryName,
    required this.categoryType,
    this.createdAt,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] ?? 0,
      limitAmount: json['limitAmount'] ?? 0,
      spentAmount: json['spentAmount'] ?? 0,
      remainingAmount: json['remainingAmount'] ?? 0,
      usedPercentage: json['usedPercentage'] ?? 0,
      exceeded: json['exceeded'] ?? false,
      year: json['year'] ?? 0,
      month: json['month'] ?? 0,
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      categoryType: json['categoryType'] ?? '',
      createdAt: json['createdAt'],
    );
  }
}
