package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.request.CategoryRequest;
import smartfinance.dto.response.CategoryResponse;
import smartfinance.service.CategoryService;

import java.util.List;

@RestController
@RequestMapping("/api/categories")
@RequiredArgsConstructor
public class CategoryController {

    private final CategoryService categoryService;

    @PostMapping
    public CategoryResponse createCategory(
            Authentication authentication,
            @Valid @RequestBody CategoryRequest request
    ) {
        return categoryService.createCategory(authentication.getName(), request);
    }

    @GetMapping
    public List<CategoryResponse> getCategories(Authentication authentication) {
        return categoryService.getCategories(authentication.getName());
    }

    @GetMapping("/{id}")
    public CategoryResponse getCategoryById(
            Authentication authentication,
            @PathVariable Long id
    ) {
        return categoryService.getCategoryById(authentication.getName(), id);
    }

    @PutMapping("/{id}")
    public CategoryResponse updateCategory(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody CategoryRequest request
    ) {
        return categoryService.updateCategory(authentication.getName(), id, request);
    }

    @DeleteMapping("/{id}")
    public void deleteCategory(
            Authentication authentication,
            @PathVariable Long id
    ) {
        categoryService.deleteCategory(authentication.getName(), id);
    }
}