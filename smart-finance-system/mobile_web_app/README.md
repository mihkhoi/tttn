# Smart Finance - Mobile & Web App

Flutter application cho hệ thống quản lý tài chính thông minh.

## Yêu cầu
- Flutter SDK 3.9+
- Dart 3.x

## Cài đặt

```bash
flutter pub get
```

## Chạy
 
```bash
flutter run -d chrome     # Web
flutter run -d edge       # Web (Edge)
flutter run               # Mobile (chọn device)
```

### 📱 Chạy trên điện thoại thật (Real Device)
1. **Thiết lập:** Bật *Developer Options* $\rightarrow$ *USB Debugging* trên điện thoại.
2. **Mạng:** Kết nối điện thoại và máy tính vào **cùng một mạng Wi-Fi**.
3. **Cấu hình IP:** 
   - Tìm IP máy tính (ví dụ: `192.168.1.15`) qua lệnh `ipconfig`.
   - Thay `10.0.2.2` thành IP này trong file `lib/core/constants/api_constants.dart`.
4. **Chạy:** Sử dụng lệnh `flutter run` và chọn thiết bị thật.


## Cấu trúc thư mục

```
lib/
├── core/
│   ├── constants/    # API base URL
│   ├── network/      # Dio client, interceptors
│   ├── storage/      # Token storage (SharedPreferences)
│   └── themes/       # AppTheme, AppColors, AppSpacing
├── features/
│   ├── admin/        # Admin Panel (users, stats)
│   ├── auth/         # Login, Register
│   ├── budgets/      # Budget CRUD + AI recommendations
│   ├── categories/   # Category CRUD
│   ├── chatbot/      # AI Chat assistant
│   ├── dashboard/    # Dashboard, reports, trends, insights
│   ├── missions/     # Savings missions
│   ├── onboarding/   # First-time onboarding
│   ├── profile/      # User profile, change password
│   ├── recurring/    # Recurring transactions
│   └── transactions/ # Transaction CRUD + AI classification
└── shared/
    ├── themes/       # Design system
    ├── utils/        # AppNavigator
    └── widgets/      # AppShell (sidebar + bottom nav)
```

## Analyze

```bash
flutter analyze
# No issues found!
```

## API Base URL

- Web: `http://localhost:8080/api`
- Mobile (emulator): `http://10.0.2.2:8080/api`
