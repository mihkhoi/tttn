package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import smartfinance.dto.request.CategoryRequest;
import smartfinance.dto.response.CategoryResponse;
import smartfinance.entity.Category;
import smartfinance.entity.User;
import smartfinance.repository.CategoryRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.CategoryService;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CategoryServiceImpl implements CategoryService {

    private final CategoryRepository categoryRepository;
    private final UserRepository userRepository;

    @Override
    @Transactional
    public CategoryResponse createCategory(String email, CategoryRequest request) {
        User user = getUserByEmail(email);

        boolean exists = categoryRepository.existsByNameIgnoreCaseAndTypeAndUserId(
                request.getName(),
                request.getType(),
                user.getId()
        );

        if (exists) {
            throw new RuntimeException("Category already exists");
        }

        Category category = Category.builder()
                .name(request.getName())
                .type(request.getType())
                .user(user)
                .build();

        Category savedCategory = categoryRepository.save(category);

        return mapToResponse(savedCategory);
    }

    @Override
    public List<CategoryResponse> getCategories(String email) {
        User user = getUserByEmail(email);

        return categoryRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    public CategoryResponse getCategoryById(String email, Long id) {
        User user = getUserByEmail(email);

        Category category = categoryRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Category not found"));

        return mapToResponse(category);
    }

    @Override
    @Transactional
    public CategoryResponse updateCategory(String email, Long id, CategoryRequest request) {
        User user = getUserByEmail(email);

        Category category = categoryRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Category not found"));

        boolean exists = categoryRepository.existsByNameIgnoreCaseAndTypeAndUserId(
                request.getName(),
                request.getType(),
                user.getId()
        );

        if (exists && (!category.getName().equalsIgnoreCase(request.getName())
                || category.getType() != request.getType())) {
            throw new RuntimeException("Category already exists");
        }

        category.setName(request.getName());
        category.setType(request.getType());

        Category updatedCategory = categoryRepository.save(category);

        return mapToResponse(updatedCategory);
    }

    @Override
    @Transactional
    public void deleteCategory(String email, Long id) {
        User user = getUserByEmail(email);

        Category category = categoryRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Category not found"));

        categoryRepository.delete(category);
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }

    private CategoryResponse mapToResponse(Category category) {
        return CategoryResponse.builder()
                .id(category.getId())
                .name(category.getName())
                .type(category.getType())
                .createdAt(category.getCreatedAt())
                .build();
    }
}