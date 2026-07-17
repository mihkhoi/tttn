import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/providers/auth_provider.dart';
import 'admin_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final AdminService _adminService = AdminService();
  AdminStats? _stats;
  List<UserResponse>? _users;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _adminService.getStats(),
        _adminService.getAllUsers(),
      ]);
      setState(() {
        _stats = results[0] as AdminStats;
        _users = results[1] as List<UserResponse>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin')),
        body: const Center(
          child: Text('Bạn không có quyền truy cập trang này'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Lỗi: $_error'))
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_stats != null) _buildStatsGrid(),
        const SizedBox(height: 24),
        Text(
          'Người dùng (${_users?.length ?? 0})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (_users != null) _buildUserList(),
      ],
    );
  }

  Widget _buildStatsGrid() {
    final stats = [
      _StatCard('Người dùng', _stats!.totalUsers.toString(), Icons.people),
      _StatCard('Giao dịch', _stats!.totalTransactions.toString(), Icons.receipt),
      _StatCard('Danh mục', _stats!.totalCategories.toString(), Icons.category),
      _StatCard('Ngân sách', _stats!.totalBudgets.toString(), Icons.account_balance_wallet),
      _StatCard('Tài khoản NH', _stats!.totalBankAccounts.toString(), Icons.account_balance),
      _StatCard('Định kỳ', _stats!.totalRecurringTransactions.toString(), Icons.repeat),
      _StatCard('Kết nối NH', _stats!.totalBankConnections.toString(), Icons.link),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thống kê hệ thống',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.5,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final s = stats[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(s.icon, size: 28, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 4),
                    Text(
                      s.value,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      s.label,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildUserList() {
    return Column(
      children: _users!.map((u) => _buildUserTile(u)).toList(),
    );
  }

  Widget _buildUserTile(UserResponse user) {
    final isAdminManagement = user.isAdmin;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isAdminManagement ? Colors.amber.shade100 : Colors.grey.shade200,
          child: Icon(
            isAdminManagement ? Icons.shield : Icons.person,
            color: isAdminManagement ? Colors.amber.shade800 : Colors.grey.shade700,
          ),
        ),
        title: Text(user.fullName),
        subtitle: Text(
          '${user.email} · ${user.role}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: isAdminManagement
            ? null
            : PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'promote') {
                    try {
                      await _adminService.updateUserRole(user.id, 'ADMIN');
                      _loadData();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${user.fullName} đã được nâng lên ADMIN')),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Lỗi: $e')),
                        );
                      }
                    }
                  } else if (value == 'delete') {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Xác nhận xoá'),
                        content: Text('Xoá người dùng "${user.fullName}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Huỷ'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Xoá', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      try {
                        await _adminService.deleteUser(user.id);
                        _loadData();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Đã xoá "${user.fullName}"')),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Lỗi: $e')),
                          );
                        }
                      }
                    }
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'promote', child: Text('Nâng lên ADMIN')),
                  const PopupMenuItem(value: 'delete', child: Text('Xoá', style: TextStyle(color: Colors.red))),
                ],
              ),
      ),
    );
  }
}

class _StatCard {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard(this.label, this.value, this.icon);
}
