import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/auth_response.dart';

class AuthService {
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/register',
        data: {'fullName': fullName, 'email': email, 'password': password},
      );

      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<String> forgotPassword({required String email}) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/forgot-password',
        data: {'email': email},
      );
      return response.data['message'] as String;
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<String> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/verify-otp',
        data: {'email': email, 'otp': otp},
      );
      return response.data['message'] as String;
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<String> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/reset-password',
        data: {'email': email, 'newPassword': newPassword},
      );
      return response.data['message'] as String;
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
