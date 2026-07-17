import 'package:flutter/foundation.dart';

class ApiConstants {
  /// IP máy tính chạy backend — tìm bằng `ipconfig` (mục "IPv4 Address")
  /// Chỉ dùng cho thiết bị thật (Android/iOS) không cùng WiFi.
  static const String _realDeviceHost = '192.168.1.6';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8081/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      // 10.0.2.2 — chuẩn Android Emulator
      // Nếu chạy trên máy thật qua USB, chạy lệnh:
      //   adb reverse tcp:8081 tcp:8081
      // rồi đổi thành 'http://localhost:8081/api'
      return 'http://10.0.2.2:8081/api';
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS Simulator dùng localhost được
      // iOS thật cần IP máy tính (giống _realDeviceHost)
      return 'http://localhost:8081/api';
    }

    return 'http://$_realDeviceHost:8081/api';
  }
}
