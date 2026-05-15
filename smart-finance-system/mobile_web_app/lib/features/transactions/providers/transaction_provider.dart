import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _transactionService = TransactionService();

  bool isLoading = false;
  String? errorMessage;
  List<TransactionModel> transactions = [];

  Future<void> loadTransactions() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      transactions = await _transactionService.getTransactions();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> createTransaction({
    required num amount,
    required String description,
    required String transactionDate,
    required int categoryId,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _transactionService.createTransaction(
        amount: amount,
        description: description,
        transactionDate: transactionDate,
        categoryId: categoryId,
      );

      await loadTransactions();

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<bool> updateTransaction({
    required int id,
    required num amount,
    required String description,
    required String transactionDate,
    required int categoryId,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _transactionService.updateTransaction(
        id: id,
        amount: amount,
        description: description,
        transactionDate: transactionDate,
        categoryId: categoryId,
      );

      await loadTransactions();

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<bool> deleteTransaction(int id) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _transactionService.deleteTransaction(id);

      await loadTransactions();

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }
}
