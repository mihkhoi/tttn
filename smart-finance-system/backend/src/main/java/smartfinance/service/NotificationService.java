package smartfinance.service;

import smartfinance.dto.response.NotificationResponse;

import java.util.List;

public interface NotificationService {
    List<NotificationResponse> getNotifications(String email);
    List<NotificationResponse> getUnreadNotifications(String email);
    long getUnreadCount(String email);
    void markAsRead(String email, Long id);
    void markAllAsRead(String email);
    NotificationResponse createNotification(String email, String title, String message, smartfinance.constant.NotificationType type);
}
