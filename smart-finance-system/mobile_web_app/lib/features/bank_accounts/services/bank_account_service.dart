import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/bank_account_model.dart';

class BankAccountService {
  Future<List<BankAccountModel>> getAll() async {
    try {
      final response = await ApiClient.dio.get('/bank-accounts');

      final List data = response.data as List;

      return data.map((item) => BankAccountModel.fromJson(item)).toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<BankAccountModel> create({
    required String accountName,
    String? accountNumber,
    String? bankName,
    required num balance,
    bool isDefault = false,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/bank-accounts',
        data: {
          'accountName': accountName,
          'accountNumber': accountNumber,
          'bankName': bankName,
          'balance': balance,
          'isDefault': isDefault,
        },
      );

      return BankAccountModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<BankAccountModel> update({
    required int id,
    required String accountName,
    String? accountNumber,
    String? bankName,
    required num balance,
    bool isDefault = false,
  }) async {
    try {
      final response = await ApiClient.dio.put(
        '/bank-accounts/$id',
        data: {
          'accountName': accountName,
          'accountNumber': accountNumber,
          'bankName': bankName,
          'balance': balance,
          'isDefault': isDefault,
        },
      );

      return BankAccountModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<void> delete(int id) async {
    try {
      await ApiClient.dio.delete('/bank-accounts/$id');
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  String _getErrorMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      if (data['message'] != null) return data['message'].toString();
      if (data['validationErrors'] != null) return data['validationErrors'].toString();
    }

    return 'Cannot process bank account request';
  }
}
