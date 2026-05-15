class TransactionModel {
  final int id;
  final num amount;
  final String? description;
  final String transactionDate;
  final int categoryId;
  final String categoryName;
  final String type;
  final String? createdAt;

  TransactionModel({
    required this.id,
    required this.amount,
    this.description,
    required this.transactionDate,
    required this.categoryId,
    required this.categoryName,
    required this.type,
    this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? 0,
      amount: json['amount'] ?? 0,
      description: json['description'],
      transactionDate: json['transactionDate'] ?? '',
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      type: json['type'] ?? '',
      createdAt: json['createdAt'],
    );
  }
}
