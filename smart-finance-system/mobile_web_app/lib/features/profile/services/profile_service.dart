import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class ProfileService {
  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
  }) async {
    try {
      final response = await ApiClient.dio.put(
        '/users/me',
        data: {'fullName': fullName},
      );

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await ApiClient.dio.put(
        '/auth/change-password',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  String _getErrorMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      if (data['message'] != null) {
        return data['message'].toString();
      }

      if (data['validationErrors'] != null) {
        return data['validationErrors'].toString();
      }
    }

    return 'Something went wrong';
  }
}
