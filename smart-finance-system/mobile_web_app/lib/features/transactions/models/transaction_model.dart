class TransactionModel {
  final int id;
  final num amount;
  final String? description;
  final String transactionDate;
  final int categoryId;
  final String categoryName;
  final String type;
  final int? bankAccountId;
  final String? bankAccountName;
  final String? createdAt;
  final String? currency;
  final num? exchangeRate;

  TransactionModel({
    required this.id,
    required this.amount,
    this.description,
    required this.transactionDate,
    required this.categoryId,
    required this.categoryName,
    required this.type,
    this.bankAccountId,
    this.bankAccountName,
    this.createdAt,
    this.currency = 'VND',
    this.exchangeRate = 1,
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
      bankAccountId: json['bankAccountId'],
      bankAccountName: json['bankAccountName'],
      createdAt: json['createdAt'],
      currency: json['currency'] ?? 'VND',
      exchangeRate: json['exchangeRate'] ?? 1,
    );
  }
}
