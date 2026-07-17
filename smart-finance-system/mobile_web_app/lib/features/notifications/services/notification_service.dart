import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationService {
  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await ApiClient.dio.get('/notifications');
      final List data = response.data as List;
      return data.map((item) => NotificationModel.fromJson(item)).toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<List<NotificationModel>> getUnreadNotifications() async {
    try {
      final response = await ApiClient.dio.get('/notifications/unread');
      final List data = response.data as List;
      return data.map((item) => NotificationModel.fromJson(item)).toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await ApiClient.dio.get('/notifications/unread-count');
      return response.data as int;
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await ApiClient.dio.put('/notifications/$id/read');
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await ApiClient.dio.put('/notifications/read-all');
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  String _getErrorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] != null) return data['message'].toString();
    }
    return 'Cannot process notification request';
  }
}
