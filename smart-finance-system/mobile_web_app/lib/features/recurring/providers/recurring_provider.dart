import 'package:flutter/material.dart';
import '../models/recurring_transaction_model.dart';
import '../services/recurring_service.dart';

class RecurringProvider extends ChangeNotifier {
  final RecurringService _service = RecurringService();

  bool isLoading = false;
  String? errorMessage;
  List<RecurringTransactionModel> items = [];

  Future<void> load() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      items = await _service.getAll();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> create({
    required num amount,
    String? description,
    required String frequency,
    required String nextDate,
    String? endDate,
    required int categoryId,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _service.create(
        amount: amount,
        description: description,
        frequency: frequency,
        nextDate: nextDate,
        endDate: endDate,
        categoryId: categoryId,
      );

      await load();

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<bool> update({
    required int id,
    required num amount,
    String? description,
    required String frequency,
    required String nextDate,
    String? endDate,
    required int categoryId,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _service.update(
        id: id,
        amount: amount,
        description: description,
        frequency: frequency,
        nextDate: nextDate,
        endDate: endDate,
        categoryId: categoryId,
      );

      await load();

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<void> toggleActive(int id) async {
    try {
      await _service.toggleActive(id);
      await load();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> delete(int id) async {
    try {
      await _service.delete(id);
      await load();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<int> processNow() async {
    try {
      final result = await _service.processNow();
      final count = result['processed'] as int? ?? 0;
      await load();
      return count;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return 0;
    }
  }
}
