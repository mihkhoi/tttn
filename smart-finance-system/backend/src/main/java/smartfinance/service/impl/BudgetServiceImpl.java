package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import smartfinance.dto.request.BudgetRequest;
import smartfinance.dto.response.BudgetResponse;
import smartfinance.entity.Budget;
import smartfinance.entity.Category;
import smartfinance.entity.User;
import smartfinance.repository.BudgetRepository;
import smartfinance.repository.CategoryRepository;
import smartfinance.repository.TransactionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.BudgetService;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class BudgetServiceImpl implements BudgetService {

    private final BudgetRepository budgetRepository;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;
    private final TransactionRepository transactionRepository;

    @Override
    @Transactional
    public BudgetResponse createBudget(String email, BudgetRequest request) {
        User user = getUserByEmail(email);
        Category category = getCategoryByIdAndUserId(request.getCategoryId(), user.getId());

        boolean exists = budgetRepository.existsByUserIdAndCategoryIdAndYearAndMonth(
                user.getId(),
                category.getId(),
                request.getYear(),
                request.getMonth()
        );

        if (exists) {
            throw new RuntimeException("Budget already exists for this category and month");
        }

        Budget budget = Budget.builder()
                .limitAmount(request.getLimitAmount())
                .year(request.getYear())
                .month(request.getMonth())
                .category(category)
                .user(user)
                .build();

        Budget savedBudget = budgetRepository.save(budget);

        return mapToResponse(savedBudget);
    }

    @Override
    public List<BudgetResponse> getBudgets(String email, Integer year, Integer month) {
        User user = getUserByEmail(email);

        return budgetRepository.findByUserIdAndYearAndMonthOrderByCreatedAtDesc(
                        user.getId(),
                        year,
                        month
                )
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    public BudgetResponse getBudgetById(String email, Long id) {
        User user = getUserByEmail(email);

        Budget budget = budgetRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Budget not found"));

        return mapToResponse(budget);
    }

    @Override
    @Transactional
    public BudgetResponse updateBudget(String email, Long id, BudgetRequest request) {
        User user = getUserByEmail(email);

        Budget budget = budgetRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Budget not found"));

        Category category = getCategoryByIdAndUserId(request.getCategoryId(), user.getId());

        boolean exists = budgetRepository.existsByUserIdAndCategoryIdAndYearAndMonth(
                user.getId(),
                category.getId(),
                request.getYear(),
                request.getMonth()
        );

        boolean sameBudgetKey =
                budget.getCategory().getId().equals(category.getId())
                        && budget.getYear().equals(request.getYear())
                        && budget.getMonth().equals(request.getMonth());

        if (exists && !sameBudgetKey) {
            throw new RuntimeException("Budget already exists for this category and month");
        }

        budget.setLimitAmount(request.getLimitAmount());
        budget.setYear(request.getYear());
        budget.setMonth(request.getMonth());
        budget.setCategory(category);

        Budget updatedBudget = budgetRepository.save(budget);

        return mapToResponse(updatedBudget);
    }

    @Override
    @Transactional
    public void deleteBudget(String email, Long id) {
        User user = getUserByEmail(email);

        Budget budget = budgetRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Budget not found"));

        budgetRepository.delete(budget);
    }

    private BudgetResponse mapToResponse(Budget budget) {
        LocalDate startDate = LocalDate.of(budget.getYear(), budget.getMonth(), 1);
        LocalDate endDate = startDate.withDayOfMonth(startDate.lengthOfMonth());

        BigDecimal spentAmount = transactionRepository.sumAmountByUserIdAndCategoryIdAndDateRange(
                budget.getUser().getId(),
                budget.getCategory().getId(),
                startDate,
                endDate
        );

        BigDecimal remainingAmount = budget.getLimitAmount().subtract(spentAmount);
        boolean exceeded = spentAmount.compareTo(budget.getLimitAmount()) > 0;

        double usedPercentage = spentAmount
                .multiply(BigDecimal.valueOf(100))
                .divide(budget.getLimitAmount(), 2, RoundingMode.HALF_UP)
                .doubleValue();

        return BudgetResponse.builder()
                .id(budget.getId())
                .limitAmount(budget.getLimitAmount())
                .spentAmount(spentAmount)
                .remainingAmount(remainingAmount)
                .usedPercentage(usedPercentage)
                .exceeded(exceeded)
                .year(budget.getYear())
                .month(budget.getMonth())
                .categoryId(budget.getCategory().getId())
                .categoryName(budget.getCategory().getName())
                .categoryType(budget.getCategory().getType())
                .createdAt(budget.getCreatedAt())
                .build();
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }

    private Category getCategoryByIdAndUserId(Long categoryId, Long userId) {
        return categoryRepository.findByIdAndUserId(categoryId, userId)
                .orElseThrow(() -> new RuntimeException("Category not found"));
    }
}