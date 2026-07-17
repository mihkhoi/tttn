import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  bool isLoading = false;
  String? errorMessage;
  List<NotificationModel> notifications = [];
  int unreadCount = 0;

  Future<void> loadNotifications() async {
    try {
      isLoading = true;
      notifyListeners();
      notifications = await _notificationService.getNotifications();
      unreadCount = await _notificationService.getUnreadCount();
      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> markAsRead(int id) async {
    await _notificationService.markAsRead(id);
    await loadNotifications();
  }

  Future<void> markAllAsRead() async {
    await _notificationService.markAllAsRead();
    await loadNotifications();
  }
}
