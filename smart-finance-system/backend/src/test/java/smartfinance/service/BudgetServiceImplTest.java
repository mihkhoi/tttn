package smartfinance.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import smartfinance.constant.CategoryType;
import smartfinance.dto.request.BudgetRequest;
import smartfinance.dto.response.BudgetResponse;
import smartfinance.entity.Budget;
import smartfinance.entity.Category;
import smartfinance.entity.User;
import smartfinance.repository.BudgetRepository;
import smartfinance.repository.CategoryRepository;
import smartfinance.repository.TransactionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.impl.BudgetServiceImpl;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class BudgetServiceImplTest {

    private BudgetRepository budgetRepository;
    private UserRepository userRepository;
    private CategoryRepository categoryRepository;
    private TransactionRepository transactionRepository;
    private BudgetServiceImpl budgetService;

    private User sampleUser;
    private Category sampleCategory;
    private Budget sampleBudget;

    @BeforeEach
    void setUp() {
        budgetRepository = mock(BudgetRepository.class);
        userRepository = mock(UserRepository.class);
        categoryRepository = mock(CategoryRepository.class);
        transactionRepository = mock(TransactionRepository.class);

        budgetService = new BudgetServiceImpl(
                budgetRepository,
                userRepository,
                categoryRepository,
                transactionRepository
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

        sampleBudget = Budget.builder()
                .id(1L)
                .limitAmount(BigDecimal.valueOf(2_000_000))
                .year(2026)
                .month(5)
                .category(sampleCategory)
                .user(sampleUser)
                .createdAt(LocalDateTime.now())
                .build();
    }

    @Test
    void createBudget_ShouldReturnBudgetResponse_WhenDataIsValid() {
        BudgetRequest request = new BudgetRequest();
        request.setLimitAmount(BigDecimal.valueOf(2_000_000));
        request.setYear(2026);
        request.setMonth(5);
        request.setCategoryId(1L);

        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleCategory));
        when(budgetRepository.existsByUserIdAndCategoryIdAndYearAndMonth(
                anyLong(),
                anyLong(),
                anyInt(),
                anyInt()
        )).thenReturn(false);

        when(budgetRepository.save(any(Budget.class))).thenAnswer(invocation -> {
            Budget budget = invocation.getArgument(0);
            budget.setId(1L);
            budget.setCreatedAt(LocalDateTime.now());
            return budget;
        });

        when(transactionRepository.sumAmountByUserIdAndCategoryIdAndDateRange(
                anyLong(),
                anyLong(),
                any(),
                any()
        )).thenReturn(BigDecimal.valueOf(45000));

        BudgetResponse response = budgetService.createBudget("a@gmail.com", request);

        assertNotNull(response);
        assertEquals(1L, response.getId());
        assertEquals(0, BigDecimal.valueOf(2_000_000).compareTo(response.getLimitAmount()));
        assertEquals(0, BigDecimal.valueOf(45000).compareTo(response.getSpentAmount()));
        assertEquals(0, BigDecimal.valueOf(1_955_000).compareTo(response.getRemainingAmount()));
        assertEquals(2.25, response.getUsedPercentage());
        assertFalse(response.getExceeded());
        assertEquals(2026, response.getYear());
        assertEquals(5, response.getMonth());
        assertEquals(1L, response.getCategoryId());
        assertEquals("Ăn uống", response.getCategoryName());
        assertEquals(CategoryType.EXPENSE, response.getCategoryType());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(budgetRepository, times(1))
                .existsByUserIdAndCategoryIdAndYearAndMonth(anyLong(), anyLong(), anyInt(), anyInt());
        verify(budgetRepository, times(1)).save(any(Budget.class));
        verify(transactionRepository, times(1))
                .sumAmountByUserIdAndCategoryIdAndDateRange(anyLong(), anyLong(), any(), any());
    }

    @Test
    void createBudget_ShouldThrowException_WhenBudgetAlreadyExists() {
        BudgetRequest request = new BudgetRequest();
        request.setLimitAmount(BigDecimal.valueOf(2_000_000));
        request.setYear(2026);
        request.setMonth(5);
        request.setCategoryId(1L);

        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleCategory));
        when(budgetRepository.existsByUserIdAndCategoryIdAndYearAndMonth(
                anyLong(),
                anyLong(),
                anyInt(),
                anyInt()
        )).thenReturn(true);

        RuntimeException exception = assertThrows(
                RuntimeException.class,
                () -> budgetService.createBudget("a@gmail.com", request)
        );

        assertEquals("Budget already exists for this category and month", exception.getMessage());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(budgetRepository, times(1))
                .existsByUserIdAndCategoryIdAndYearAndMonth(anyLong(), anyLong(), anyInt(), anyInt());
        verify(budgetRepository, never()).save(any(Budget.class));
    }

    @Test
    void getBudgets_ShouldReturnBudgetList() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(budgetRepository.findByUserIdAndYearAndMonthOrderByCreatedAtDesc(
                anyLong(),
                anyInt(),
                anyInt()
        )).thenReturn(List.of(sampleBudget));
        when(transactionRepository.sumAmountByUserIdAndCategoryIdAndDateRange(
                anyLong(),
                anyLong(),
                any(),
                any()
        )).thenReturn(BigDecimal.valueOf(100000));

        List<BudgetResponse> responses = budgetService.getBudgets(
                "a@gmail.com",
                2026,
                5
        );

        assertNotNull(responses);
        assertEquals(1, responses.size());

        BudgetResponse response = responses.get(0);

        assertEquals(1L, response.getId());
        assertEquals("Ăn uống", response.getCategoryName());
        assertEquals(0, BigDecimal.valueOf(100000).compareTo(response.getSpentAmount()));
        assertEquals(0, BigDecimal.valueOf(1_900_000).compareTo(response.getRemainingAmount()));
        assertEquals(5.0, response.getUsedPercentage());
        assertFalse(response.getExceeded());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(budgetRepository, times(1))
                .findByUserIdAndYearAndMonthOrderByCreatedAtDesc(anyLong(), anyInt(), anyInt());
        verify(transactionRepository, times(1))
                .sumAmountByUserIdAndCategoryIdAndDateRange(anyLong(), anyLong(), any(), any());
    }

    @Test
    void getBudgetById_ShouldReturnBudget_WhenBudgetExists() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(budgetRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleBudget));
        when(transactionRepository.sumAmountByUserIdAndCategoryIdAndDateRange(
                anyLong(),
                anyLong(),
                any(),
                any()
        )).thenReturn(BigDecimal.valueOf(2_100_000));

        BudgetResponse response = budgetService.getBudgetById(
                "a@gmail.com",
                1L
        );

        assertNotNull(response);
        assertEquals(1L, response.getId());
        assertEquals(0, BigDecimal.valueOf(2_100_000).compareTo(response.getSpentAmount()));
        assertEquals(0, BigDecimal.valueOf(-100_000).compareTo(response.getRemainingAmount()));
        assertEquals(105.0, response.getUsedPercentage());
        assertTrue(response.getExceeded());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(budgetRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(transactionRepository, times(1))
                .sumAmountByUserIdAndCategoryIdAndDateRange(anyLong(), anyLong(), any(), any());
    }

    @Test
    void getBudgetById_ShouldThrowException_WhenBudgetNotFound() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(budgetRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.empty());

        RuntimeException exception = assertThrows(
                RuntimeException.class,
                () -> budgetService.getBudgetById("a@gmail.com", 999L)
        );

        assertEquals("Budget not found", exception.getMessage());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(budgetRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(transactionRepository, never())
                .sumAmountByUserIdAndCategoryIdAndDateRange(anyLong(), anyLong(), any(), any());
    }

    @Test
    void updateBudget_ShouldReturnUpdatedBudget_WhenDataIsValid() {
        BudgetRequest request = new BudgetRequest();
        request.setLimitAmount(BigDecimal.valueOf(2_500_000));
        request.setYear(2026);
        request.setMonth(5);
        request.setCategoryId(1L);

        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(budgetRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleBudget));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleCategory));
        when(budgetRepository.existsByUserIdAndCategoryIdAndYearAndMonth(
                anyLong(),
                anyLong(),
                anyInt(),
                anyInt()
        )).thenReturn(true);
        when(budgetRepository.save(any(Budget.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));
        when(transactionRepository.sumAmountByUserIdAndCategoryIdAndDateRange(
                anyLong(),
                anyLong(),
                any(),
                any()
        )).thenReturn(BigDecimal.valueOf(500000));

        BudgetResponse response = budgetService.updateBudget(
                "a@gmail.com",
                1L,
                request
        );

        assertNotNull(response);
        assertEquals(1L, response.getId());
        assertEquals(0, BigDecimal.valueOf(2_500_000).compareTo(response.getLimitAmount()));
        assertEquals(0, BigDecimal.valueOf(500000).compareTo(response.getSpentAmount()));
        assertEquals(0, BigDecimal.valueOf(2_000_000).compareTo(response.getRemainingAmount()));
        assertEquals(20.0, response.getUsedPercentage());
        assertFalse(response.getExceeded());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(budgetRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(budgetRepository, times(1))
                .existsByUserIdAndCategoryIdAndYearAndMonth(anyLong(), anyLong(), anyInt(), anyInt());
        verify(budgetRepository, times(1)).save(any(Budget.class));
    }

    @Test
    void deleteBudget_ShouldDeleteBudget_WhenBudgetExists() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(budgetRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleBudget));

        budgetService.deleteBudget("a@gmail.com", 1L);

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(budgetRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(budgetRepository, times(1)).delete(sampleBudget);
    }
}