package smartfinance.service;

import smartfinance.dto.request.CategoryRequest;
import smartfinance.dto.response.CategoryResponse;

import java.util.List;

public interface CategoryService {

    CategoryResponse createCategory(String email, CategoryRequest request);

    List<CategoryResponse> getCategories(String email);

    CategoryResponse getCategoryById(String email, Long id);

    CategoryResponse updateCategory(String email, Long id, CategoryRequest request);

    void deleteCategory(String email, Long id);
}