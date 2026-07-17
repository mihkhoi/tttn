import '../../../core/network/api_client.dart';

class AdminService {
  Future<List<UserResponse>> getAllUsers() async {
    final response = await ApiClient.dio.get('/admin/users');
    return (response.data as List)
        .map((json) => UserResponse.fromJson(json))
        .toList();
  }

  Future<AdminStats> getStats() async {
    final response = await ApiClient.dio.get('/admin/stats');
    return AdminStats.fromJson(response.data);
  }

  Future<void> updateUserRole(int userId, String role) async {
    await ApiClient.dio.put('/admin/users/$userId/role', data: {'role': role});
  }

  Future<void> deleteUser(int userId) async {
    await ApiClient.dio.delete('/admin/users/$userId');
  }
}

class UserResponse {
  final int id;
  final String fullName;
  final String email;
  final String role;
  final String? preferredCurrency;
  final String? createdAt;

  UserResponse({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.preferredCurrency,
    this.createdAt,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      id: json['id'],
      fullName: json['fullName'],
      email: json['email'],
      role: json['role'],
      preferredCurrency: json['preferredCurrency'],
      createdAt: json['createdAt'],
    );
  }

  bool get isAdmin => role == 'ADMIN';
}

class AdminStats {
  final int totalUsers;
  final int totalTransactions;
  final int totalCategories;
  final int totalBudgets;
  final int totalBankAccounts;
  final int totalRecurringTransactions;
  final int totalBankConnections;

  AdminStats({
    required this.totalUsers,
    required this.totalTransactions,
    required this.totalCategories,
    required this.totalBudgets,
    required this.totalBankAccounts,
    required this.totalRecurringTransactions,
    required this.totalBankConnections,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalUsers: json['totalUsers'] ?? 0,
      totalTransactions: json['totalTransactions'] ?? 0,
      totalCategories: json['totalCategories'] ?? 0,
      totalBudgets: json['totalBudgets'] ?? 0,
      totalBankAccounts: json['totalBankAccounts'] ?? 0,
      totalRecurringTransactions: json['totalRecurringTransactions'] ?? 0,
      totalBankConnections: json['totalBankConnections'] ?? 0,
    );
  }
}
