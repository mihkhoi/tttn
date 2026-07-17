package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import smartfinance.dto.request.TransactionRequest;
import smartfinance.dto.response.TransactionResponse;
import smartfinance.entity.BankAccount;
import smartfinance.entity.Category;
import smartfinance.entity.Transaction;
import smartfinance.entity.User;
import smartfinance.repository.BankAccountRepository;
import smartfinance.repository.CategoryRepository;
import smartfinance.repository.TransactionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.constant.CategoryType;
import smartfinance.dto.request.AiClassificationRequest;
import smartfinance.dto.response.AiClassificationResponse;
import smartfinance.service.AiService;
import smartfinance.service.TransactionService;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import smartfinance.dto.response.PagedResponse;

import java.util.List;

@Service
@RequiredArgsConstructor
public class TransactionServiceImpl implements TransactionService {

    private final TransactionRepository transactionRepository;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;
    private final BankAccountRepository bankAccountRepository;
    private final AiService aiService;

    @Override
    @Transactional
    public TransactionResponse createTransaction(String email, TransactionRequest request) {
        User user = getUserByEmail(email);

        Category category;
        if (request.getCategoryId() != null) {
            category = getCategoryByIdAndUserId(request.getCategoryId(), user.getId());
        } else if (request.getDescription() != null && !request.getDescription().isBlank()) {
            category = classifyAndGetCategory(request.getDescription(), user);
        } else {
            category = getDefaultCategory(user);
        }

        BankAccount bankAccount = null;
        if (request.getBankAccountId() != null) {
            bankAccount = bankAccountRepository.findByIdAndUserId(
                    request.getBankAccountId(), user.getId())
                    .orElse(null);
        }

        Transaction transaction = Transaction.builder()
                .amount(request.getAmount())
                .description(request.getDescription())
                .transactionDate(request.getTransactionDate())
                .category(category)
                .user(user)
                .bankAccount(bankAccount)
                .currency(request.getCurrency() != null ? request.getCurrency() : "VND")
                .build();

        Transaction savedTransaction = transactionRepository.save(transaction);

        return mapToResponse(savedTransaction);
    }

    @Override
    public List<TransactionResponse> getTransactions(String email) {
        User user = getUserByEmail(email);

        return transactionRepository.findByUserIdOrderByTransactionDateDescCreatedAtDesc(user.getId())
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    public PagedResponse<TransactionResponse> getTransactionsPaged(String email, int page, int size) {
        User user = getUserByEmail(email);

        Page<Transaction> txPage = transactionRepository.findByUserId(user.getId(),
                PageRequest.of(page, size, org.springframework.data.domain.Sort.by(
                        org.springframework.data.domain.Sort.Direction.DESC, "transactionDate")));

        List<TransactionResponse> content = txPage.getContent().stream()
                .map(this::mapToResponse)
                .toList();

        return PagedResponse.<TransactionResponse>builder()
                .content(content)
                .page(txPage.getNumber())
                .size(txPage.getSize())
                .totalElements(txPage.getTotalElements())
                .totalPages(txPage.getTotalPages())
                .last(txPage.isLast())
                .build();
    }

    @Override
    public TransactionResponse getTransactionById(String email, Long id) {
        User user = getUserByEmail(email);

        Transaction transaction = transactionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Transaction not found"));

        return mapToResponse(transaction);
    }

    @Override
    @Transactional
    public TransactionResponse updateTransaction(String email, Long id, TransactionRequest request) {
        User user = getUserByEmail(email);

        Transaction transaction = transactionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Transaction not found"));

        Category category;
        if (request.getCategoryId() != null) {
            category = getCategoryByIdAndUserId(request.getCategoryId(), user.getId());
        } else if (request.getDescription() != null && !request.getDescription().isBlank()) {
            category = classifyAndGetCategory(request.getDescription(), user);
        } else {
            category = transaction.getCategory();
        }

        BankAccount bankAccount = null;
        if (request.getBankAccountId() != null) {
            bankAccount = bankAccountRepository.findByIdAndUserId(
                    request.getBankAccountId(), user.getId())
                    .orElse(null);
        }

        transaction.setAmount(request.getAmount());
        transaction.setDescription(request.getDescription());
        transaction.setTransactionDate(request.getTransactionDate());
        transaction.setCategory(category);
        transaction.setBankAccount(bankAccount);
        if (request.getCurrency() != null) {
            transaction.setCurrency(request.getCurrency());
        }

        Transaction updatedTransaction = transactionRepository.save(transaction);

        return mapToResponse(updatedTransaction);
    }

    @Override
    @Transactional
    public void deleteTransaction(String email, Long id) {
        User user = getUserByEmail(email);

        Transaction transaction = transactionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Transaction not found"));

        transactionRepository.delete(transaction);
    }

    @Override
    @Transactional
    public void deleteTransactions(String email, List<Long> ids) {
        User user = getUserByEmail(email);

        List<Transaction> transactions = transactionRepository.findAllById(ids).stream()
                .filter(t -> t.getUser().getId().equals(user.getId()))
                .toList();

        transactionRepository.deleteAll(transactions);
    }

    private Category classifyAndGetCategory(String description, User user) {
        try {
            AiClassificationRequest req = new AiClassificationRequest();
            req.setDescription(description);
            AiClassificationResponse aiResp = aiService.classifyTransaction(req);
            String predictedCategory = aiResp.getPredictedCategory();

            if (predictedCategory != null) {
                CategoryType type = "INCOME".equals(aiResp.getPredictedType())
                        ? CategoryType.INCOME : CategoryType.EXPENSE;

                return categoryRepository.findByNameAndUserId(predictedCategory, user.getId())
                        .orElseGet(() -> createCategory(predictedCategory, type, user));
            }
        } catch (Exception e) {
            // fall through to default
        }
        return getDefaultCategory(user);
    }

    private Category getDefaultCategory(User user) {
        return categoryRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
                .stream().findFirst()
                .orElseGet(() -> createCategory("Khác", CategoryType.EXPENSE, user));
    }

    private Category createCategory(String name, CategoryType type, User user) {
        Category category = Category.builder()
                .name(name)
                .type(type)
                .user(user)
                .build();
        return categoryRepository.save(category);
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }

    private Category getCategoryByIdAndUserId(Long categoryId, Long userId) {
        return categoryRepository.findByIdAndUserId(categoryId, userId)
                .orElseThrow(() -> new RuntimeException("Category not found"));
    }

    private TransactionResponse mapToResponse(Transaction transaction) {
        TransactionResponse.TransactionResponseBuilder builder = TransactionResponse.builder()
                .id(transaction.getId())
                .amount(transaction.getAmount())
                .description(transaction.getDescription())
                .transactionDate(transaction.getTransactionDate())
                .categoryId(transaction.getCategory().getId())
                .categoryName(transaction.getCategory().getName())
                .type(transaction.getCategory().getType())
                .createdAt(transaction.getCreatedAt());

        if (transaction.getBankAccount() != null) {
            builder.bankAccountId(transaction.getBankAccount().getId());
            builder.bankAccountName(transaction.getBankAccount().getAccountName());
        }

        builder.currency(transaction.getCurrency());
        builder.exchangeRate(transaction.getExchangeRate());

        return builder.build();
    }
}
