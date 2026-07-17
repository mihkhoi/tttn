import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile_web_app/main.dart';

void main() {
  testWidgets('App hiển thị OnboardingScreen khi chưa hoàn thành onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': false});

    await tester.pumpWidget(const SmartFinanceApp());
    await tester.pumpAndSettle();

    expect(find.text('Quản lý tài chính thông minh'), findsOneWidget);
    expect(find.text('Bỏ qua'), findsOneWidget);
    expect(find.text('Tiếp theo'), findsOneWidget);
  });

  testWidgets('App hiển thị LoginScreen khi đã hoàn thành onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});

    await tester.pumpWidget(const SmartFinanceApp());
    await tester.pumpAndSettle();

    expect(find.text('Smart Finance'), findsOneWidget);
    expect(find.text('Chào mừng bạn trở lại!'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mật khẩu'), findsOneWidget);
  });
}
