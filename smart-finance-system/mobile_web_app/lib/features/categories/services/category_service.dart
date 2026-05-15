import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../models/category_model.dart';

class CategoryService {
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await ApiClient.dio.get('/categories');

      final List data = response.data as List;

      return data.map((item) => CategoryModel.fromJson(item)).toList();
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<CategoryModel> createCategory({
    required String name,
    required String type,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/categories',
        data: {'name': name, 'type': type},
      );

      return CategoryModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<CategoryModel> updateCategory({
    required int id,
    required String name,
    required String type,
  }) async {
    try {
      final response = await ApiClient.dio.put(
        '/categories/$id',
        data: {'name': name, 'type': type},
      );

      return CategoryModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await ApiClient.dio.delete('/categories/$id');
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

    return 'Cannot process category request';
  }
}
