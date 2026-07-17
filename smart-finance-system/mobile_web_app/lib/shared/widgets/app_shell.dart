import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/bank_accounts/screens/bank_account_screen.dart';
import '../../features/budgets/screens/budget_screen.dart';
import '../../features/categories/screens/category_screen.dart';
import '../../features/chatbot/screens/chatbot_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/recurring/screens/recurring_screen.dart';
import '../../features/transactions/screens/transaction_screen.dart';
import '../../features/admin/admin_screen.dart';
import '../../features/backup/screens/backup_screen.dart';
import '../../features/notifications/providers/notification_provider.dart';
import '../../features/notifications/screens/notification_screen.dart';
import '../themes/app_theme.dart';
import '../utils/app_navigator.dart';

class AppShell extends StatefulWidget {
  final int initialIndex;

  const AppShell({super.key, this.initialIndex = 0});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int selectedIndex;

  static const int _tabDashboard = 0;
  static const int _tabTransactions = 1;
  static const int _tabBudget = 2;
  static const int _tabChat = 3;
  static const int _tabMore = 4;

  Future<void> logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    AppNavigator.pushAndRemoveUntil(context, const LoginScreen(), (_) => false);
  }

  void _showMoreSheet() {
    final user = context.read<AuthProvider>().currentUser;
    final isAdmin = user?.isAdmin ?? false;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              _moreTile(ctx, Icons.category_outlined, 'Danh mục', () {
                Navigator.pop(ctx);
                AppNavigator.push(context, const CategoryScreen());
              }),
              _moreTile(ctx, Icons.repeat_outlined, 'Định kỳ', () {
                Navigator.pop(ctx);
                AppNavigator.push(context, const RecurringScreen());
              }),
              _moreTile(ctx, Icons.account_balance_outlined, 'Ngân hàng', () {
                Navigator.pop(ctx);
                AppNavigator.push(context, const BankAccountScreen());
              }),
              _moreTile(ctx, Icons.notifications_outlined, 'Thông báo', () {
                Navigator.pop(ctx);
                AppNavigator.push(context, const NotificationScreen());
              }, badge: ctx.watch<NotificationProvider>().unreadCount),
              _moreTile(ctx, Icons.backup_outlined, 'Sao lưu', () {
                Navigator.pop(ctx);
                AppNavigator.push(context, const BackupScreen());
              }),
              if (isAdmin)
                _moreTile(ctx, Icons.shield_outlined, 'Admin', () {
                  Navigator.pop(ctx);
                  AppNavigator.push(context, const AdminScreen());
                }),
              const Divider(indent: 16, endIndent: 16),
              _moreTile(ctx, Icons.person_outlined, 'Hồ sơ', () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ));
              }),
              _moreTile(ctx, Icons.logout_outlined, 'Đăng xuất', () {
                Navigator.pop(ctx);
                logout();
              }, color: AppColors.error),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _moreTile(BuildContext ctx, IconData icon, String label,
      VoidCallback onTap, {Color? color, int badge = 0}) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: color)),
      trailing: badge > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            )
          : null,
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 800;

    if (isWide) {
      return _buildWideLayout();
    }
    return _buildMobileLayout();
  }

  Widget _buildMobileLayout() {
    final pages = <Widget>[
      const DashboardScreen(showAppBar: false),
      const TransactionScreen(),
      const BudgetScreen(),
      const ChatbotScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex >= pages.length ? 0 : selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          if (index == _tabMore) {
            _showMoreSheet();
            return;
          }
          setState(() => selectedIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: Icon(selectedIndex == _tabDashboard
                ? Icons.dashboard
                : Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(selectedIndex == _tabTransactions
                ? Icons.receipt_long
                : Icons.receipt_long_outlined),
            label: 'Giao dịch',
          ),
          NavigationDestination(
            icon: Icon(selectedIndex == _tabBudget
                ? Icons.account_balance_wallet
                : Icons.account_balance_wallet_outlined),
            label: 'Ngân sách',
          ),
          NavigationDestination(
            icon: Icon(selectedIndex == _tabChat
                ? Icons.smart_toy
                : Icons.smart_toy_outlined),
            label: 'Trợ lý AI',
          ),
          const NavigationDestination(
            icon: Icon(Icons.more_horiz_outlined),
            selectedIcon: Icon(Icons.more_horiz),
            label: 'Thêm',
          ),
        ],
      ),
    );
  }

  Widget _buildWideLayout() {
    final user = context.watch<AuthProvider>().currentUser;
    final isAdmin = user?.isAdmin ?? false;

    final items = <_NavigationItem>[
      _NavigationItem(label: 'Dashboard', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard),
      _NavigationItem(label: 'Giao dịch', icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long),
      _NavigationItem(label: 'Danh mục', icon: Icons.category_outlined, selectedIcon: Icons.category),
      _NavigationItem(label: 'Ngân sách', icon: Icons.account_balance_wallet_outlined, selectedIcon: Icons.account_balance_wallet),
      _NavigationItem(label: 'Trợ lý AI', icon: Icons.smart_toy_outlined, selectedIcon: Icons.smart_toy),
      _NavigationItem(label: 'Định kỳ', icon: Icons.repeat_outlined, selectedIcon: Icons.repeat),
      _NavigationItem(label: 'Ngân hàng', icon: Icons.account_balance_outlined, selectedIcon: Icons.account_balance),
      _NavigationItem(label: 'Thông báo', icon: Icons.notifications_outlined, selectedIcon: Icons.notifications),
      _NavigationItem(label: 'Sao lưu', icon: Icons.backup_outlined, selectedIcon: Icons.backup),
    ];
    if (isAdmin) {
      items.add(_NavigationItem(label: 'Admin', icon: Icons.shield_outlined, selectedIcon: Icons.shield));
    }

    final pages = <Widget>[
      const DashboardScreen(showAppBar: false),
      const TransactionScreen(),
      const CategoryScreen(),
      const BudgetScreen(),
      const ChatbotScreen(),
      const RecurringScreen(),
      const BankAccountScreen(),
      const NotificationScreen(),
      const BackupScreen(),
    ];
    if (isAdmin) {
      pages.add(const AdminScreen());
    }

    if (selectedIndex >= pages.length) selectedIndex = 0;

    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(items, pages),
          Expanded(child: pages[selectedIndex]),
        ],
      ),
    );
  }

  Widget _buildSidebar(List<_NavigationItem> items, List<Widget> pages) {
    final user = context.watch<AuthProvider>().currentUser;

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.outline)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.savings, color: AppColors.textOnPrimary),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Smart Finance',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.sm),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected = selectedIndex == index;

                  final unreadCount = context.watch<NotificationProvider>().unreadCount;
                  final isNotification = item.label == 'Thông báo';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: ListTile(
                      selected: selected,
                      selectedTileColor: AppColors.surfaceVariant,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: isNotification && unreadCount > 0
                          ? Badge(
                              label: Text(unreadCount.toString(),
                                  style: const TextStyle(fontSize: 10)),
                              child: Icon(
                                selected ? item.selectedIcon : item.icon,
                                color: selected ? AppColors.accent : AppColors.textSecondary,
                              ),
                            )
                          : Icon(
                              selected ? item.selectedIcon : item.icon,
                              color: selected ? AppColors.accent : AppColors.textSecondary,
                            ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                          color: selected ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ),
                      onTap: () => setState(() => selectedIndex = index),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const ProfileScreen(),
                    )),
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppColors.surfaceVariant,
                          child: Icon(Icons.person, color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            user?.fullName ?? 'User',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: AppColors.textSecondary, size: 20),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: logout,
                      icon: const Icon(Icons.logout, size: 20),
                      label: const Text('Đăng xuất'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}
