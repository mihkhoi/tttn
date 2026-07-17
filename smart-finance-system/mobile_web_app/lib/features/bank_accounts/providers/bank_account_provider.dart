import 'package:flutter/material.dart';
import '../models/bank_account_model.dart';
import '../services/bank_account_service.dart';

class BankAccountProvider extends ChangeNotifier {
  final BankAccountService _service = BankAccountService();

  bool isLoading = false;
  String? errorMessage;
  List<BankAccountModel> accounts = [];

  Future<void> load() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      accounts = await _service.getAll();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> create({
    required String accountName,
    String? accountNumber,
    String? bankName,
    required num balance,
    bool isDefault = false,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _service.create(
        accountName: accountName,
        accountNumber: accountNumber,
        bankName: bankName,
        balance: balance,
        isDefault: isDefault,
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
    required String accountName,
    String? accountNumber,
    String? bankName,
    required num balance,
    bool isDefault = false,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _service.update(
        id: id,
        accountName: accountName,
        accountNumber: accountNumber,
        bankName: bankName,
        balance: balance,
        isDefault: isDefault,
      );

      await load();

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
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
}
