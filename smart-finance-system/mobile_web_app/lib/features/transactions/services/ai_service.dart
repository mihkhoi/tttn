import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/ai_classification_response.dart';

class AiService {
  Future<AiClassificationResponse> classifyTransaction({
    required String description,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/ai/classify',
        data: {'description': description},
      );

      return AiClassificationResponse.fromJson(response.data);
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

    return 'Cannot classify transaction';
  }
}
