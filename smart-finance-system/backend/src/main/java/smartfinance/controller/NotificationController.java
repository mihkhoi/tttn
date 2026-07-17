package smartfinance.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.constant.NotificationType;
import smartfinance.dto.response.NotificationResponse;
import smartfinance.service.NotificationService;

import java.util.List;

@RestController
@RequestMapping("/api/notifications")
@RequiredArgsConstructor
public class NotificationController {

    private final NotificationService notificationService;

    @GetMapping
    public List<NotificationResponse> getAll(Authentication authentication) {
        return notificationService.getNotifications(authentication.getName());
    }

    @GetMapping("/unread")
    public List<NotificationResponse> getUnread(Authentication authentication) {
        return notificationService.getUnreadNotifications(authentication.getName());
    }

    @GetMapping("/unread-count")
    public long getUnreadCount(Authentication authentication) {
        return notificationService.getUnreadCount(authentication.getName());
    }

    @PutMapping("/{id}/read")
    public void markAsRead(Authentication authentication, @PathVariable Long id) {
        notificationService.markAsRead(authentication.getName(), id);
    }

    @PutMapping("/read-all")
    public void markAllAsRead(Authentication authentication) {
        notificationService.markAllAsRead(authentication.getName());
    }

    @PostMapping("/test")
    public NotificationResponse createTest(Authentication authentication) {
        return notificationService.createNotification(
                authentication.getName(),
                "Thông báo kiểm tra",
                "Đây là thông báo kiểm tra từ hệ thống",
                NotificationType.SYSTEM);
    }
}
