import 'package:flutter/material.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_response.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final TokenStorage _tokenStorage = TokenStorage();

  bool isLoading = false;
  String? errorMessage;
  AuthResponse? currentUser;

  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final response = await _authService.login(
        email: email,
        password: password,
      );

      await _tokenStorage.saveToken(response.accessToken);
      currentUser = response;

      isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final response = await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
      );

      await _tokenStorage.saveToken(response.accessToken);
      currentUser = response;

      isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<String> forgotPassword({required String email}) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final message = await _authService.forgotPassword(email: email);

      isLoading = false;
      notifyListeners();

      return message;
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<String> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final message = await _authService.verifyOtp(email: email, otp: otp);

      isLoading = false;
      notifyListeners();

      return message;
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<String> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final message = await _authService.resetPassword(
        email: email,
        newPassword: newPassword,
      );

      isLoading = false;
      notifyListeners();

      return message;
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  void updateProfile(String fullName) {
    currentUser?.fullName = fullName;
    notifyListeners();
  }

  Future<void> logout() async {
    await _tokenStorage.clearToken();
    currentUser = null;
    notifyListeners();
  }
}
