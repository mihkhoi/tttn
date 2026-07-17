class BankAccountModel {
  final int id;
  final String accountName;
  final String? accountNumber;
  final String? bankName;
  final num balance;
  final bool isDefault;
  final String? createdAt;

  BankAccountModel({
    required this.id,
    required this.accountName,
    this.accountNumber,
    this.bankName,
    required this.balance,
    required this.isDefault,
    this.createdAt,
  });

  factory BankAccountModel.fromJson(Map<String, dynamic> json) {
    return BankAccountModel(
      id: json['id'] ?? 0,
      accountName: json['accountName'] ?? '',
      accountNumber: json['accountNumber'],
      bankName: json['bankName'],
      balance: json['balance'] ?? 0,
      isDefault: json['default'] ?? json['isDefault'] ?? false,
      createdAt: json['createdAt'],
    );
  }
}
