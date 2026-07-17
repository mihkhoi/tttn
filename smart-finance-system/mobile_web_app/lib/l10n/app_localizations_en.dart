// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Finance';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navCategories => 'Categories';

  @override
  String get navBudget => 'Budget';

  @override
  String get navMissions => 'Missions';

  @override
  String get navAiAssistant => 'AI Assistant';

  @override
  String get navRecurring => 'Recurring';

  @override
  String get navBankAccounts => 'Bank Accounts';

  @override
  String get navLoans => 'Loans';

  @override
  String get navSubscriptions => 'Subscriptions';

  @override
  String get navChallenges => 'Challenges';

  @override
  String get navImport => 'Import';

  @override
  String get navScan => 'Scan';

  @override
  String get navPayments => 'Payments';

  @override
  String get navBackup => 'Backup';

  @override
  String get greeting => 'Hello';

  @override
  String get reportPeriod => 'Report Period';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get apply => 'Apply';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get confirm => 'Confirm';

  @override
  String get refresh => 'Refresh';

  @override
  String get loading => 'Loading...';

  @override
  String get noData => 'No data available';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get totalIncome => 'Total Income';

  @override
  String get totalExpense => 'Total Expense';

  @override
  String get balance => 'Balance';

  @override
  String get transactions => 'Transactions';

  @override
  String get budgetVsActual => 'Budget vs Actual';

  @override
  String get savingsSuggestion => 'Savings Suggestion';

  @override
  String get dailySpending => 'Daily Spending';

  @override
  String get paymentCalendar => 'Payment Calendar';

  @override
  String get backupRestore => 'Backup & Restore';

  @override
  String get exportData => 'Export Data';

  @override
  String get importData => 'Import Data';

  @override
  String get bankIntegration => 'Bank Integration';

  @override
  String get connectBank => 'Connect Bank';

  @override
  String get syncNow => 'Sync Now';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get budget => 'Budget';

  @override
  String get actual => 'Actual';

  @override
  String get exceeded => 'Exceeded';

  @override
  String get remaining => 'Remaining';

  @override
  String usedPercent(Object percent) {
    return 'Used $percent%';
  }

  @override
  String daysRemaining(Object days) {
    return '$days days left';
  }

  @override
  String overdue(Object days) {
    return 'Overdue by $days days';
  }

  @override
  String get dueToday => 'Due Today';

  @override
  String get notificationUnread => 'Unread';

  @override
  String get notificationMarkRead => 'Mark as read';

  @override
  String get notificationMarkAllRead => 'Mark all as read';
}
