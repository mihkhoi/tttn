import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mobile_web_app/core/network/api_client.dart';
import '../models/bank_connection.dart';

class BankConnectionProvider extends ChangeNotifier {
  List<BankConnection> _connections = [];
  bool _loading = false;
  String? _error;

  List<BankConnection> get connections => _connections;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await ApiClient.dio.get('/bank-connections');
      final List data = response.data as List;
      _connections = data
          .map((e) => BankConnection.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> create(Map<String, dynamic> body) async {
    try {
      await ApiClient.dio.post('/bank-connections', data: body);
      await load();
      return true;
    } on DioException {
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await ApiClient.dio.delete('/bank-connections/$id');
      await load();
      return true;
    } on DioException {
      return false;
    }
  }

  Future<String> sync(int id) async {
    try {
      final response = await ApiClient.dio.post('/bank-connections/$id/sync');
      return response.data as String;
    } on DioException {
      return 'Lỗi đồng bộ';
    }
  }
}
