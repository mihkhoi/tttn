// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Smart Finance';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navTransactions => 'Giao dịch';

  @override
  String get navCategories => 'Danh mục';

  @override
  String get navBudget => 'Ngân sách';

  @override
  String get navMissions => 'Nhiệm vụ';

  @override
  String get navAiAssistant => 'Trợ lý AI';

  @override
  String get navRecurring => 'Định kỳ';

  @override
  String get navBankAccounts => 'Ngân hàng';

  @override
  String get navLoans => 'Vay/Nợ';

  @override
  String get navSubscriptions => 'Đăng ký';

  @override
  String get navChallenges => 'Thử thách';

  @override
  String get navImport => 'Import';

  @override
  String get navScan => 'Scan';

  @override
  String get navPayments => 'Thanh toán';

  @override
  String get navBackup => 'Sao lưu';

  @override
  String get greeting => 'Xin chào';

  @override
  String get reportPeriod => 'Kỳ báo cáo';

  @override
  String get month => 'Tháng';

  @override
  String get year => 'Năm';

  @override
  String get apply => 'Áp dụng';

  @override
  String get cancel => 'Hủy';

  @override
  String get save => 'Lưu';

  @override
  String get delete => 'Xóa';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get refresh => 'Làm mới';

  @override
  String get loading => 'Đang tải...';

  @override
  String get noData => 'Không có dữ liệu';

  @override
  String get error => 'Lỗi';

  @override
  String get success => 'Thành công';

  @override
  String get totalIncome => 'Tổng thu';

  @override
  String get totalExpense => 'Tổng chi';

  @override
  String get balance => 'Số dư';

  @override
  String get transactions => 'Giao dịch';

  @override
  String get budgetVsActual => 'Ngân sách vs Thực tế';

  @override
  String get savingsSuggestion => 'Gợi ý tiết kiệm';

  @override
  String get dailySpending => 'Chi tiêu theo ngày';

  @override
  String get paymentCalendar => 'Lịch thanh toán';

  @override
  String get backupRestore => 'Sao lưu & Phục hồi';

  @override
  String get exportData => 'Xuất dữ liệu';

  @override
  String get importData => 'Phục hồi dữ liệu';

  @override
  String get bankIntegration => 'Tích hợp ngân hàng';

  @override
  String get connectBank => 'Kết nối ngân hàng';

  @override
  String get syncNow => 'Đồng bộ ngay';

  @override
  String get income => 'Thu nhập';

  @override
  String get expense => 'Chi tiêu';

  @override
  String get budget => 'Ngân sách';

  @override
  String get actual => 'Thực tế';

  @override
  String get exceeded => 'Đã vượt';

  @override
  String get remaining => 'Còn lại';

  @override
  String usedPercent(Object percent) {
    return 'Đã dùng $percent%';
  }

  @override
  String daysRemaining(Object days) {
    return 'Còn $days ngày';
  }

  @override
  String overdue(Object days) {
    return 'Quá hạn $days ngày';
  }

  @override
  String get dueToday => 'Hôm nay';

  @override
  String get notificationUnread => 'Chưa đọc';

  @override
  String get notificationMarkRead => 'Đánh dấu đã đọc';

  @override
  String get notificationMarkAllRead => 'Đánh dấu tất cả đã đọc';
}
