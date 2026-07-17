import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class BudgetRecommendationService {
  Future<List<Map<String, dynamic>>> getRecommendations({
    required double totalIncome,
    required List<Map<String, dynamic>> categories,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/ai/budget-recommendations',
        data: {
          'totalIncome': totalIncome,
          'categories': categories,
        },
      );

      final recs = response.data['recommendations'] as List?;
      return recs?.cast<Map<String, dynamic>>() ?? [];
    } on DioException {
      return [];
    }
  }
}
