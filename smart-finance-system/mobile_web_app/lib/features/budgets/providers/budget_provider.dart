import 'package:flutter/material.dart';
import '../models/budget_model.dart';
import '../services/budget_service.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetService _budgetService = BudgetService();

  bool isLoading = false;
  String? errorMessage;
  List<BudgetModel> budgets = [];

  Future<void> loadBudgets({required int year, required int month}) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      budgets = await _budgetService.getBudgets(year: year, month: month);

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> createBudget({
    required num limitAmount,
    required int year,
    required int month,
    required int categoryId,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _budgetService.createBudget(
        limitAmount: limitAmount,
        year: year,
        month: month,
        categoryId: categoryId,
      );

      await loadBudgets(year: year, month: month);

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<bool> updateBudget({
    required int id,
    required num limitAmount,
    required int year,
    required int month,
    required int categoryId,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _budgetService.updateBudget(
        id: id,
        limitAmount: limitAmount,
        year: year,
        month: month,
        categoryId: categoryId,
      );

      await loadBudgets(year: year, month: month);

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<bool> deleteBudget({
    required int id,
    required int year,
    required int month,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _budgetService.deleteBudget(id);

      await loadBudgets(year: year, month: month);

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }
}
