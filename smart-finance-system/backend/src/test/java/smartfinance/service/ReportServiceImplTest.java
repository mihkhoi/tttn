package smartfinance.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import smartfinance.constant.CategoryType;
import smartfinance.dto.response.CategoryStatisticResponse;
import smartfinance.dto.response.DashboardSummaryResponse;
import smartfinance.entity.User;
import smartfinance.repository.TransactionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.impl.ReportServiceImpl;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class ReportServiceImplTest {

    private UserRepository userRepository;
    private TransactionRepository transactionRepository;
    private ReportServiceImpl reportService;

    private User sampleUser;

    @BeforeEach
    void setUp() {
        userRepository = mock(UserRepository.class);
        transactionRepository = mock(TransactionRepository.class);

        reportService = new ReportServiceImpl(
                userRepository,
                transactionRepository
        );

        sampleUser = User.builder()
                .id(1L)
                .fullName("Nguyen Van A")
                .email("a@gmail.com")
                .password("encoded-password")
                .createdAt(LocalDateTime.now())
                .build();
    }

    @Test
    void getDashboardSummary_ShouldReturnSummary_WhenUserExists() {
        when(userRepository.findByEmail(anyString()))
                .thenReturn(Optional.of(sampleUser));

        when(transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                anyLong(),
                eq(CategoryType.INCOME),
                any(),
                any()
        )).thenReturn(BigDecimal.valueOf(5_000_000));

        when(transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                anyLong(),
                eq(CategoryType.EXPENSE),
                any(),
                any()
        )).thenReturn(BigDecimal.valueOf(165_000));

        when(transactionRepository.countByUserIdAndDateRange(
                anyLong(),
                any(),
                any()
        )).thenReturn(3L);

        DashboardSummaryResponse response = reportService.getDashboardSummary(
                "a@gmail.com",
                2026,
                5
        );

        assertNotNull(response);
        assertEquals(2026, response.getYear());
        assertEquals(5, response.getMonth());
        assertEquals(0, BigDecimal.valueOf(5_000_000).compareTo(response.getTotalIncome()));
        assertEquals(0, BigDecimal.valueOf(165_000).compareTo(response.getTotalExpense()));
        assertEquals(0, BigDecimal.valueOf(4_835_000).compareTo(response.getBalance()));
        assertEquals(3L, response.getTotalTransactions());

        verify(userRepository, times(1)).findByEmail(anyString());

        verify(transactionRepository, times(1))
                .sumAmountByUserIdAndTypeAndDateRange(
                        anyLong(),
                        eq(CategoryType.INCOME),
                        any(),
                        any()
                );

        verify(transactionRepository, times(1))
                .sumAmountByUserIdAndTypeAndDateRange(
                        anyLong(),
                        eq(CategoryType.EXPENSE),
                        any(),
                        any()
                );

        verify(transactionRepository, times(1))
                .countByUserIdAndDateRange(anyLong(), any(), any());
    }

    @Test
    void getDashboardSummary_ShouldThrowException_WhenUserNotFound() {
        when(userRepository.findByEmail(anyString()))
                .thenReturn(Optional.empty());

        RuntimeException exception = assertThrows(
                RuntimeException.class,
                () -> reportService.getDashboardSummary(
                        "notfound@gmail.com",
                        2026,
                        5
                )
        );

        assertEquals("User not found", exception.getMessage());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(transactionRepository, never())
                .sumAmountByUserIdAndTypeAndDateRange(anyLong(), any(), any(), any());
        verify(transactionRepository, never())
                .countByUserIdAndDateRange(anyLong(), any(), any());
    }

    @Test
    void getCategoryStatistics_ShouldReturnStatistics_WhenUserExists() {
        when(userRepository.findByEmail(anyString()))
                .thenReturn(Optional.of(sampleUser));

        Object[] incomeRow = new Object[]{
                2L,
                "Lương",
                CategoryType.INCOME,
                BigDecimal.valueOf(5_000_000)
        };

        Object[] expenseRow = new Object[]{
                3L,
                "Ăn uống",
                CategoryType.EXPENSE,
                BigDecimal.valueOf(165_000)
        };

        when(transactionRepository.getCategoryStatistics(
                anyLong(),
                any(),
                any()
        )).thenReturn(List.of(incomeRow, expenseRow));

        List<CategoryStatisticResponse> responses =
                reportService.getCategoryStatistics(
                        "a@gmail.com",
                        2026,
                        5
                );

        assertNotNull(responses);
        assertEquals(2, responses.size());

        CategoryStatisticResponse income = responses.get(0);
        assertEquals(2L, income.getCategoryId());
        assertEquals("Lương", income.getCategoryName());
        assertEquals(CategoryType.INCOME, income.getCategoryType());
        assertEquals(0, BigDecimal.valueOf(5_000_000).compareTo(income.getTotalAmount()));

        CategoryStatisticResponse expense = responses.get(1);
        assertEquals(3L, expense.getCategoryId());
        assertEquals("Ăn uống", expense.getCategoryName());
        assertEquals(CategoryType.EXPENSE, expense.getCategoryType());
        assertEquals(0, BigDecimal.valueOf(165_000).compareTo(expense.getTotalAmount()));

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(transactionRepository, times(1))
                .getCategoryStatistics(anyLong(), any(), any());
    }

    @Test
    void getCategoryStatistics_ShouldThrowException_WhenUserNotFound() {
        when(userRepository.findByEmail(anyString()))
                .thenReturn(Optional.empty());

        RuntimeException exception = assertThrows(
                RuntimeException.class,
                () -> reportService.getCategoryStatistics(
                        "notfound@gmail.com",
                        2026,
                        5
                )
        );

        assertEquals("User not found", exception.getMessage());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(transactionRepository, never())
                .getCategoryStatistics(anyLong(), any(), any());
    }
}