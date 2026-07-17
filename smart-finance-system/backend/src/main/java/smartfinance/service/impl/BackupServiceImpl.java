package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import smartfinance.constant.RecurringFrequency;
import smartfinance.dto.response.*;
import smartfinance.entity.*;
import smartfinance.repository.*;
import smartfinance.service.BackupService;

import java.util.List;

@Service
@RequiredArgsConstructor
public class BackupServiceImpl implements BackupService {

    private final UserRepository userRepository;
    private final TransactionRepository transactionRepository;
    private final CategoryRepository categoryRepository;
    private final BudgetRepository budgetRepository;
    private final RecurringTransactionRepository recurringTransactionRepository;
    private final BankAccountRepository bankAccountRepository;

    @Override
    @Transactional(readOnly = true)
    public BackupDataResponse exportData(String email) {
        User user = getUserByEmail(email);
        Long uid = user.getId();

        List<TransactionResponse> transactions = transactionRepository
                .findByUserIdOrderByTransactionDateDescCreatedAtDesc(uid)
                .stream().map(t -> TransactionResponse.builder()
                        .id(t.getId()).amount(t.getAmount()).description(t.getDescription())
                        .transactionDate(t.getTransactionDate()).categoryId(t.getCategory().getId())
                        .categoryName(t.getCategory().getName()).type(t.getCategory().getType())
                        .currency(t.getCurrency()).createdAt(t.getCreatedAt()).build())
                .toList();

        List<CategoryResponse> categories = categoryRepository.findByUserIdOrderByCreatedAtDesc(uid)
                .stream().map(c -> CategoryResponse.builder()
                        .id(c.getId()).name(c.getName()).type(c.getType()).build())
                .toList();

        List<BudgetResponse> budgets = budgetRepository.findByUserIdOrderByCreatedAtDesc(uid)
                .stream().map(b -> BudgetResponse.builder()
                        .id(b.getId()).limitAmount(b.getLimitAmount()).year(b.getYear()).month(b.getMonth())
                        .categoryId(b.getCategory().getId()).categoryName(b.getCategory().getName())
                        .categoryType(b.getCategory().getType()).createdAt(b.getCreatedAt()).build())
                .toList();

        List<RecurringTransactionResponse> recurring = recurringTransactionRepository.findByUserIdOrderByNextDateAsc(uid)
                .stream().map(r -> RecurringTransactionResponse.builder()
                        .id(r.getId()).amount(r.getAmount()).description(r.getDescription())
                        .frequency(r.getFrequency().name()).nextDate(r.getNextDate()).endDate(r.getEndDate())
                        .isActive(r.isActive()).categoryId(r.getCategory().getId())
                        .categoryName(r.getCategory().getName()).createdAt(r.getCreatedAt()).build())
                .toList();

        List<BankAccountResponse> bankAccounts = bankAccountRepository.findByUserIdOrderByIsDefaultDescCreatedAtDesc(uid)
                .stream().map(ba -> BankAccountResponse.builder()
                        .id(ba.getId()).accountName(ba.getAccountName()).accountNumber(ba.getAccountNumber())
                        .bankName(ba.getBankName()).balance(ba.getBalance()).isDefault(ba.isDefault())
                        .createdAt(ba.getCreatedAt()).build())
                .toList();

        return BackupDataResponse.builder()
                .transactions(transactions).categories(categories).budgets(budgets)
                .recurringTransactions(recurring).bankAccounts(bankAccounts)
                .build();
    }

    @Override
    @Transactional
    public void importData(String email, BackupDataResponse data) {
        User user = getUserByEmail(email);

        if (data.getCategories() != null) {
            for (CategoryResponse cat : data.getCategories()) {
                if (!categoryRepository.existsByNameIgnoreCaseAndTypeAndUserId(cat.getName(), cat.getType(), user.getId())) {
                    categoryRepository.save(Category.builder()
                            .name(cat.getName()).type(cat.getType()).user(user).build());
                }
            }
        }

        if (data.getTransactions() != null) {
            var allCats = categoryRepository.findByUserIdOrderByCreatedAtDesc(user.getId());
            for (TransactionResponse t : data.getTransactions()) {
                Category cat = allCats.stream()
                        .filter(c -> c.getName().equals(t.getCategoryName()))
                        .findFirst().orElse(allCats.getFirst());
                transactionRepository.save(Transaction.builder()
                        .amount(t.getAmount()).description(t.getDescription())
                        .transactionDate(t.getTransactionDate()).category(cat).user(user)
                        .currency(t.getCurrency() != null ? t.getCurrency() : "VND")
                        .build());
            }
        }

        if (data.getBudgets() != null) {
            var allCats = categoryRepository.findByUserIdOrderByCreatedAtDesc(user.getId());
            for (BudgetResponse b : data.getBudgets()) {
                Category cat = allCats.stream()
                        .filter(c -> c.getName().equals(b.getCategoryName()))
                        .findFirst().orElse(allCats.getFirst());
                budgetRepository.save(Budget.builder()
                        .limitAmount(b.getLimitAmount()).year(b.getYear()).month(b.getMonth())
                        .category(cat).user(user).build());
            }
        }

        if (data.getRecurringTransactions() != null) {
            var allCats = categoryRepository.findByUserIdOrderByCreatedAtDesc(user.getId());
            for (RecurringTransactionResponse r : data.getRecurringTransactions()) {
                Category cat = allCats.stream()
                        .filter(c -> c.getName().equals(r.getCategoryName()))
                        .findFirst().orElse(allCats.getFirst());
                recurringTransactionRepository.save(RecurringTransaction.builder()
                        .amount(r.getAmount()).description(r.getDescription())
                        .frequency(RecurringFrequency.valueOf(r.getFrequency()))
                        .nextDate(r.getNextDate()).endDate(r.getEndDate())
                        .isActive(true).category(cat).user(user).build());
            }
        }

        if (data.getBankAccounts() != null) {
            for (BankAccountResponse ba : data.getBankAccounts()) {
                bankAccountRepository.save(BankAccount.builder()
                        .accountName(ba.getAccountName()).accountNumber(ba.getAccountNumber())
                        .bankName(ba.getBankName()).balance(ba.getBalance())
                        .isDefault(ba.isDefault()).user(user).build());
            }
        }
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }
}
