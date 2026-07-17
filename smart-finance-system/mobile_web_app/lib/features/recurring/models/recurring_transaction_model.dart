class RecurringTransactionModel {
  final int id;
  final num amount;
  final String? description;
  final String frequency;
  final String nextDate;
  final String? endDate;
  final bool isActive;
  final int categoryId;
  final String categoryName;
  final String categoryType;
  final String? createdAt;

  RecurringTransactionModel({
    required this.id,
    required this.amount,
    this.description,
    required this.frequency,
    required this.nextDate,
    this.endDate,
    required this.isActive,
    required this.categoryId,
    required this.categoryName,
    required this.categoryType,
    this.createdAt,
  });

  factory RecurringTransactionModel.fromJson(Map<String, dynamic> json) {
    return RecurringTransactionModel(
      id: json['id'] ?? 0,
      amount: json['amount'] ?? 0,
      description: json['description'],
      frequency: json['frequency'] ?? '',
      nextDate: json['nextDate'] ?? '',
      endDate: json['endDate'],
      isActive: json['active'] ?? json['isActive'] ?? true,
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      categoryType: json['categoryType'] ?? '',
      createdAt: json['createdAt'],
    );
  }
}
