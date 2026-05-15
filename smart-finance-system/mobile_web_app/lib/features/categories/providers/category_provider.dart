import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryService _categoryService = CategoryService();

  bool isLoading = false;
  String? errorMessage;
  List<CategoryModel> categories = [];

  Future<void> loadCategories() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      categories = await _categoryService.getCategories();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> createCategory({
    required String name,
    required String type,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _categoryService.createCategory(name: name, type: type);

      await loadCategories();

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<bool> updateCategory({
    required int id,
    required String name,
    required String type,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _categoryService.updateCategory(id: id, name: name, type: type);

      await loadCategories();

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _categoryService.deleteCategory(id);

      await loadCategories();

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();

      return false;
    }
  }
}
