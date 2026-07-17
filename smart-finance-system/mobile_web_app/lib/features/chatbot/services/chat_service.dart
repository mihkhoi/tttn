import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class ChatService {
  Future<String> sendMessage({
    required String message,
    String? context,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/ai/chat',
        data: {
          'message': message,
          'context': context,
        },
      );

      return response.data['reply'] ?? 'Xin lỗi, tôi chưa hiểu câu hỏi.';
    } on DioException {
      return 'Không thể kết nối đến AI service. Vui lòng thử lại sau.';
    }
  }
}
