package smartfinance.service;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import smartfinance.constant.CategoryType;
import smartfinance.dto.request.TransactionRequest;
import smartfinance.dto.response.TransactionResponse;
import smartfinance.entity.Category;
import smartfinance.entity.Transaction;
import smartfinance.entity.User;
import smartfinance.repository.BankAccountRepository;
import smartfinance.repository.CategoryRepository;
import smartfinance.repository.TransactionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.dto.response.AiClassificationResponse;
import smartfinance.service.impl.TransactionServiceImpl;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class TransactionServiceImplTest {

    private TransactionRepository transactionRepository;
    private UserRepository userRepository;
    private CategoryRepository categoryRepository;
    private BankAccountRepository bankAccountRepository;
    private AiService aiService;
    private TransactionServiceImpl transactionService;

    private User sampleUser;
    private Category sampleCategory;
    private Transaction sampleTransaction;

    @BeforeEach
    void setUp() {
        transactionRepository = mock(TransactionRepository.class);
        userRepository = mock(UserRepository.class);
        categoryRepository = mock(CategoryRepository.class);
        bankAccountRepository = mock(BankAccountRepository.class);
        aiService = mock(AiService.class);

        transactionService = new TransactionServiceImpl(
                transactionRepository,
                userRepository,
                categoryRepository,
                bankAccountRepository,
                aiService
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

        sampleTransaction = Transaction.builder()
                .id(1L)
                .amount(BigDecimal.valueOf(45000))
                .description("Trà sữa")
                .transactionDate(LocalDate.of(2026, 5, 1))
                .category(sampleCategory)
                .user(sampleUser)
                .createdAt(LocalDateTime.now())
                .build();
    }

    @Test
    void createTransaction_ShouldReturnTransactionResponse_WhenDataIsValid() {
        TransactionRequest request = new TransactionRequest();
        request.setAmount(BigDecimal.valueOf(45000));
        request.setDescription("Trà sữa");
        request.setTransactionDate(LocalDate.of(2026, 5, 1));
        request.setCategoryId(1L);

        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleCategory));

        when(transactionRepository.save(any(Transaction.class))).thenAnswer(invocation -> {
            Transaction transaction = invocation.getArgument(0);
            transaction.setId(1L);
            transaction.setCreatedAt(LocalDateTime.now());
            return transaction;
        });

        TransactionResponse response = transactionService.createTransaction(
                "a@gmail.com",
                request
        );

        assertNotNull(response);
        assertEquals(1L, response.getId());
        assertEquals(BigDecimal.valueOf(45000), response.getAmount());
        assertEquals("Trà sữa", response.getDescription());
        assertEquals(LocalDate.of(2026, 5, 1), response.getTransactionDate());
        assertEquals(1L, response.getCategoryId());
        assertEquals("Ăn uống", response.getCategoryName());
        assertEquals(CategoryType.EXPENSE, response.getType());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(transactionRepository, times(1)).save(any(Transaction.class));
    }

    @Test
    void createTransaction_ShouldThrowException_WhenCategoryNotFound() {
        TransactionRequest request = new TransactionRequest();
        request.setAmount(BigDecimal.valueOf(45000));
        request.setDescription("Trà sữa");
        request.setTransactionDate(LocalDate.of(2026, 5, 1));
        request.setCategoryId(999L);

        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.empty());

        RuntimeException exception = assertThrows(
                RuntimeException.class,
                () -> transactionService.createTransaction("a@gmail.com", request)
        );

        assertEquals("Category not found", exception.getMessage());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(transactionRepository, never()).save(any(Transaction.class));
    }

    @Test
    void getTransactions_ShouldReturnTransactionList() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(transactionRepository.findByUserIdOrderByTransactionDateDescCreatedAtDesc(anyLong()))
                .thenReturn(List.of(sampleTransaction));

        List<TransactionResponse> responses = transactionService.getTransactions("a@gmail.com");

        assertNotNull(responses);
        assertEquals(1, responses.size());
        assertEquals("Trà sữa", responses.get(0).getDescription());
        assertEquals(BigDecimal.valueOf(45000), responses.get(0).getAmount());
        assertEquals("Ăn uống", responses.get(0).getCategoryName());
        assertEquals(CategoryType.EXPENSE, responses.get(0).getType());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(transactionRepository, times(1))
                .findByUserIdOrderByTransactionDateDescCreatedAtDesc(anyLong());
    }

    @Test
    void getTransactionById_ShouldReturnTransaction_WhenTransactionExists() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(transactionRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleTransaction));

        TransactionResponse response = transactionService.getTransactionById(
                "a@gmail.com",
                1L
        );

        assertNotNull(response);
        assertEquals(1L, response.getId());
        assertEquals("Trà sữa", response.getDescription());
        assertEquals(BigDecimal.valueOf(45000), response.getAmount());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(transactionRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
    }

    @Test
    void getTransactionById_ShouldThrowException_WhenTransactionNotFound() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(transactionRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.empty());

        RuntimeException exception = assertThrows(
                RuntimeException.class,
                () -> transactionService.getTransactionById("a@gmail.com", 999L)
        );

        assertEquals("Transaction not found", exception.getMessage());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(transactionRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
    }

    @Test
    void updateTransaction_ShouldReturnUpdatedTransaction_WhenDataIsValid() {
        TransactionRequest request = new TransactionRequest();
        request.setAmount(BigDecimal.valueOf(55000));
        request.setDescription("Trà sữa size lớn");
        request.setTransactionDate(LocalDate.of(2026, 5, 2));
        request.setCategoryId(1L);

        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(transactionRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleTransaction));
        when(categoryRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleCategory));
        when(transactionRepository.save(any(Transaction.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        TransactionResponse response = transactionService.updateTransaction(
                "a@gmail.com",
                1L,
                request
        );

        assertNotNull(response);
        assertEquals(1L, response.getId());
        assertEquals(BigDecimal.valueOf(55000), response.getAmount());
        assertEquals("Trà sữa size lớn", response.getDescription());
        assertEquals(LocalDate.of(2026, 5, 2), response.getTransactionDate());
        assertEquals("Ăn uống", response.getCategoryName());

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(transactionRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(categoryRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(transactionRepository, times(1)).save(any(Transaction.class));
    }

    @Test
    void deleteTransaction_ShouldDeleteTransaction_WhenTransactionExists() {
        when(userRepository.findByEmail(anyString())).thenReturn(Optional.of(sampleUser));
        when(transactionRepository.findByIdAndUserId(anyLong(), anyLong()))
                .thenReturn(Optional.of(sampleTransaction));

        transactionService.deleteTransaction("a@gmail.com", 1L);

        verify(userRepository, times(1)).findByEmail(anyString());
        verify(transactionRepository, times(1)).findByIdAndUserId(anyLong(), anyLong());
        verify(transactionRepository, times(1)).delete(sampleTransaction);
    }
}