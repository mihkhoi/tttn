import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mobile_web_app/core/network/api_client.dart';

class BackupProvider extends ChangeNotifier {
  bool _loading = false;
  String? _message;
  bool _success = false;

  bool get loading => _loading;
  String? get message => _message;
  bool get success => _success;

  Future<Map<String, dynamic>?> exportData() async {
    _loading = true;
    _message = null;
    _success = false;
    notifyListeners();
    try {
      final response = await ApiClient.dio.get('/backup/export');
      _loading = false;
      notifyListeners();
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _message = 'Lỗi xuất: ${e.toString()}';
      _success = false;
      _loading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> importData(Map<String, dynamic> data) async {
    _loading = true;
    _message = null;
    _success = false;
    notifyListeners();
    try {
      await ApiClient.dio.post('/backup/import', data: data);
      _message = 'Phục hồi dữ liệu thành công!';
      _success = true;
      _loading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _message = 'Lỗi phục hồi: ${e.toString()}';
      _success = false;
      _loading = false;
      notifyListeners();
      return false;
    }
  }
}
