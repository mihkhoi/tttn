package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import smartfinance.constant.CategoryType;
import smartfinance.dto.response.CategoryStatisticResponse;
import smartfinance.dto.response.DashboardSummaryResponse;
import smartfinance.entity.User;
import smartfinance.repository.TransactionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.ReportService;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ReportServiceImpl implements ReportService {

    private final UserRepository userRepository;
    private final TransactionRepository transactionRepository;

    @Override
    public DashboardSummaryResponse getDashboardSummary(String email, Integer year, Integer month) {
        User user = getUserByEmail(email);

        LocalDate startDate = LocalDate.of(year, month, 1);
        LocalDate endDate = startDate.withDayOfMonth(startDate.lengthOfMonth());

        BigDecimal totalIncome = transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                user.getId(),
                CategoryType.INCOME,
                startDate,
                endDate
        );

        BigDecimal totalExpense = transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                user.getId(),
                CategoryType.EXPENSE,
                startDate,
                endDate
        );

        Long totalTransactions = transactionRepository.countByUserIdAndDateRange(
                user.getId(),
                startDate,
                endDate
        );

        BigDecimal balance = totalIncome.subtract(totalExpense);

        return DashboardSummaryResponse.builder()
                .year(year)
                .month(month)
                .totalIncome(totalIncome)
                .totalExpense(totalExpense)
                .balance(balance)
                .totalTransactions(totalTransactions)
                .build();
    }

    @Override
    public List<CategoryStatisticResponse> getCategoryStatistics(String email, Integer year, Integer month) {
        User user = getUserByEmail(email);

        LocalDate startDate = LocalDate.of(year, month, 1);
        LocalDate endDate = startDate.withDayOfMonth(startDate.lengthOfMonth());

        return transactionRepository.getCategoryStatistics(user.getId(), startDate, endDate)
                .stream()
                .map(row -> CategoryStatisticResponse.builder()
                        .categoryId((Long) row[0])
                        .categoryName((String) row[1])
                        .categoryType((CategoryType) row[2])
                        .totalAmount((BigDecimal) row[3])
                        .build())
                .toList();
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }
}