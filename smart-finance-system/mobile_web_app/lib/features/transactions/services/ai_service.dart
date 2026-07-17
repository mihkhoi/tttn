import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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

  Future<void> retrainClassifier({
    required String description,
    required String category,
    required String type,
  }) async {
    try {
      await ApiClient.dio.post(
        '/ai/retrain',
        data: {
          'examples': [
            {'description': description, 'category': category, 'type': type},
          ],
        },
      );
    } on DioException catch (e) {
      debugPrint('AI retrain failed: ${e.message}');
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
