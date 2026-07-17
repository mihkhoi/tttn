import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_web_app/shared/themes/app_theme.dart';
import '../providers/notification_provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications();
    });
  }

  IconData _notificationIcon(String type) {
    switch (type) {
      case 'BUDGET_ALERT': return Icons.account_balance_wallet;
      case 'SUBSCRIPTION_REMINDER': return Icons.subscriptions;
      case 'GOAL_COMPLETED': return Icons.emoji_events;
      default: return Icons.notifications;
    }
  }

  Color _notificationColor(String type) {
    switch (type) {
      case 'BUDGET_ALERT': return Colors.red;
      case 'SUBSCRIPTION_REMINDER': return Colors.blue;
      case 'GOAL_COMPLETED': return Colors.green;
      default: return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          Consumer<NotificationProvider>(
            builder: (_, provider, __) =>
                provider.unreadCount > 0
                    ? TextButton(
                        onPressed: () => provider.markAllAsRead(),
                        child: const Text('Đọc tất cả'),
                      )
                    : const SizedBox(),
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(provider.errorMessage!, style: const TextStyle(color: Colors.red)),
              ),
            );
          }
          if (provider.notifications.isEmpty) return const Center(child: Text('Không có thông báo'));
          return RefreshIndicator(
            onRefresh: provider.loadNotifications,
            child: ListView.builder(
              itemCount: provider.notifications.length,
              itemBuilder: (_, i) {
                final n = provider.notifications[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _notificationColor(n.type).withValues(alpha: 0.2),
                    child: Icon(_notificationIcon(n.type), color: _notificationColor(n.type)),
                  ),
                  title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.bold)),
                  subtitle: Text(n.message, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: n.isRead ? null : Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  ),
                  onTap: () => provider.markAsRead(n.id),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
