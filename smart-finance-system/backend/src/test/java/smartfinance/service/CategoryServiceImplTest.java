package smartfinance.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import smartfinance.constant.CategoryType;
import smartfinance.dto.request.CategoryRequest;
import smartfinance.dto.response.CategoryResponse;
import smartfinance.entity.Category;
import smartfinance.entity.User;
import smartfinance.repository.CategoryRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.impl.CategoryServiceImpl;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class CategoryServiceImplTest {

    private CategoryRepository categoryRepository;
    private UserRepository userRepository;
    private CategoryServiceImpl categoryService;

    private User sampleUser;
    private Category sampleCategory;

    @BeforeEach
    void setUp() {
        categoryRepository = mock(CategoryRepository.class);
        userRepository = mock(UserRepository.class);

        categoryService = new CategoryServiceImpl(
                categoryRepository,
                userRepository
        );

        sampleUser = User.builder()
                .id(1L)
                .fullName("Nguyen Van A")
                .email("a@gmail.com")
                .password("encoded-password")
                .createdAt(LocalDateTime.now())
                .build();

        sampleCategory = Category.builder()
                .id(1L)
                .name("Ăn uống")
                .type(CategoryType.EXPENSE)
                .user(sampleUser)
                .createdAt(LocalDateTime.now())
                .build();
    }

    @Test
    void createCategory_ShouldReturnCategoryResponse_WhenCategoryNotExists() {
        CategoryRequest request = new CategoryRequest();
        request.setName("Ăn uống");
        request.setType(CategoryType.EXPENSE);

        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.existsByNameIgnoreCaseAndTypeAndUserId(
                anyString(),
                any(CategoryType.class),
                anyLong()
        )).thenReturn(false);

        when(categoryRepository.save(any(Category.class))).thenAnswer(invocation -> {
            Category category = invocation.getArgument(0);
            category.setId(1L);
            category.setCreatedAt(LocalDateTime.now());
            return category;
        });

        CategoryResponse response = categoryService.createCategory(
                "a@gmail.com",
                request
        );

        assertNotNull(response);
        assertEquals(1L, response.getId());
        assertEquals("Ăn uống", response.getName());
        assertEquals(CategoryType.EXPENSE, response.getType());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1))
                .existsByNameIgnoreCaseAndTypeAndUserId(anyString(), any(CategoryType.class), anyLong());
        verify(categoryRepository, times(1)).save(any(Category.class));
    }

    @Test
    void createCategory_ShouldThrowException_WhenCategoryAlreadyExists() {
        CategoryRequest request = new CategoryRequest();
        request.setName("Ăn uống");
        request.setType(CategoryType.EXPENSE);

        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.existsByNameIgnoreCaseAndTypeAndUserId(
                anyString(),
                any(CategoryType.class),
                anyLong()
        )).thenReturn(true);

        RuntimeException exception = assertThrows(
                RuntimeException.class,
                () -> categoryService.createCategory("a@gmail.com", request)
        );

        assertEquals("Category already exists", exception.getMessage());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1))
                .existsByNameIgnoreCaseAndTypeAndUserId(anyString(), any(CategoryType.class), anyLong());
        verify(categoryRepository, never()).save(any(Category.class));
    }

    @Test
    void getCategories_ShouldReturnCategoryList() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.findByUserIdOrderByCreatedAtDesc(anyLong()))
                .thenReturn(List.of(sampleCategory));

        List<CategoryResponse> responses = categoryService.getCategories("a@gmail.com");

        assertNotNull(responses);
        assertEquals(1, responses.size());
        assertEquals("Ăn uống", responses.getFirst().getName());
        assertEquals(CategoryType.EXPENSE, responses.getFirst().getType());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1)).findByUserIdOrderByCreatedAtDesc(anyLong());
    }

    @Test
    void getCategoryById_ShouldReturnCategory_WhenCategoryExists() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleCategory));

        CategoryResponse response = categoryService.getCategoryById(
                "a@gmail.com",
                1L
        );

        assertNotNull(response);
        assertEquals(1L, response.getId());
        assertEquals("Ăn uống", response.getName());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
    }

    @Test
    void getCategoryById_ShouldThrowException_WhenCategoryNotFound() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.empty());

        RuntimeException exception = assertThrows(
                RuntimeException.class,
                () -> categoryService.getCategoryById("a@gmail.com", 999L)
        );

        assertEquals("Category not found", exception.getMessage());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
    }

    @Test
    void updateCategory_ShouldReturnUpdatedCategory_WhenCategoryExists() {
        CategoryRequest request = new CategoryRequest();
        request.setName("Ăn uống hằng ngày");
        request.setType(CategoryType.EXPENSE);

        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleCategory));
        when(categoryRepository.existsByNameIgnoreCaseAndTypeAndUserId(
                anyString(),
                any(CategoryType.class),
                anyLong()
        )).thenReturn(false);
        when(categoryRepository.save(any(Category.class))).thenAnswer(invocation -> invocation.getArgument(0));

        CategoryResponse response = categoryService.updateCategory(
                "a@gmail.com",
                1L,
                request
        );

        assertNotNull(response);
        assertEquals("Ăn uống hằng ngày", response.getName());
        assertEquals(CategoryType.EXPENSE, response.getType());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(categoryRepository, times(1)).save(any(Category.class));
    }

    @Test
    void deleteCategory_ShouldDeleteCategory_WhenCategoryExists() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleCategory));

        categoryService.deleteCategory("a@gmail.com", 1L);

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(categoryRepository, times(1)).delete(sampleCategory);
    }
}