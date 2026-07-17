class BankConnection {
  final int id;
  final String bankCode;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final bool connected;
  final String? lastSync;
  final String? createdAt;

  BankConnection({
    required this.id,
    required this.bankCode,
    required this.bankName,
    this.accountNumber = '',
    this.accountName = '',
    this.connected = true,
    this.lastSync,
    this.createdAt,
  });

  factory BankConnection.fromJson(Map<String, dynamic> json) {
    return BankConnection(
      id: json['id'],
      bankCode: json['bankCode'] ?? '',
      bankName: json['bankName'] ?? '',
      accountNumber: json['accountNumber'] ?? '',
      accountName: json['accountName'] ?? '',
      connected: json['connected'] ?? true,
      lastSync: json['lastSync'],
      createdAt: json['createdAt'],
    );
  }
}
