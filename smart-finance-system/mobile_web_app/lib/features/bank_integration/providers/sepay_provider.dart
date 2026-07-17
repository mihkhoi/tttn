import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mobile_web_app/core/network/api_client.dart';

class SePayProvider extends ChangeNotifier {
  bool _loading = false;
  String? _error;
  String? _apiToken;
  String? _bankAccountNumber;
  String? _bankName;
  String? _lastSyncMessage;
  List<Map<String, dynamic>> _transactions = [];

  bool get loading => _loading;
  String? get error => _error;
  String? get apiToken => _apiToken;
  String? get bankAccountNumber => _bankAccountNumber;
  String? get bankName => _bankName;
  String? get lastSyncMessage => _lastSyncMessage;
  List<Map<String, dynamic>> get transactions => _transactions;

  Future<void> loadConfig() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await ApiClient.dio.get('/sepay/config');
      if (response.statusCode == 204) {
        _apiToken = null;
        _bankAccountNumber = null;
        _bankName = null;
      } else {
        final data = response.data as Map<String, dynamic>;
        _apiToken = data['apiToken'] as String?;
        _bankAccountNumber = data['bankAccountNumber'] as String?;
        _bankName = data['bankName'] as String?;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode != 204) {
        _error = e.toString();
      }
      _apiToken = null;
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> saveConfig(String apiToken, {String? bankAccountNumber, String? bankName}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await ApiClient.dio.post('/sepay/config', data: {
        'apiToken': apiToken,
        'bankAccountNumber': bankAccountNumber ?? '',
        'bankName': bankName ?? '',
      });
      _apiToken = apiToken;
      _bankAccountNumber = bankAccountNumber;
      _bankName = bankName;
      _loading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteConfig() async {
    try {
      await ApiClient.dio.delete('/sepay/config');
      _apiToken = null;
      _bankAccountNumber = null;
      _bankName = null;
      _transactions = [];
      _lastSyncMessage = null;
      notifyListeners();
    } on DioException catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> syncTransactions() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await ApiClient.dio.post('/sepay/sync');
      _lastSyncMessage = response.data as String;
      _loading = false;
      notifyListeners();
    } on DioException catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
    }
  }
}
