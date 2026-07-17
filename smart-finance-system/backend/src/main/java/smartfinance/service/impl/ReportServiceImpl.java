package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import smartfinance.constant.CategoryType;
import smartfinance.dto.response.CategoryStatisticResponse;
import smartfinance.dto.response.DailySpendingResponse;
import smartfinance.dto.response.DashboardSummaryResponse;
import smartfinance.dto.response.TrendAnalysisResponse;
import smartfinance.dto.response.TrendItemResponse;
import smartfinance.entity.User;
import smartfinance.repository.TransactionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.ReportService;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.ArrayList;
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

    @Override
    public List<DailySpendingResponse> getDailySpending(String email, Integer year, Integer month) {
        User user = getUserByEmail(email);
        return transactionRepository.getDailySpending(user.getId(), month, year)
                .stream()
                .map(row -> DailySpendingResponse.builder()
                        .date((java.time.LocalDate) row[0])
                        .totalAmount((BigDecimal) row[1])
                        .count((long) row[2])
                        .build())
                .toList();
    }

    @Override
    public TrendAnalysisResponse getTrendAnalysis(String email, Integer year, Integer month) {
        User user = getUserByEmail(email);

        LocalDate currentStart = LocalDate.of(year, month, 1);
        LocalDate currentEnd = currentStart.withDayOfMonth(currentStart.lengthOfMonth());

        LocalDate previousStart = currentStart.minusMonths(1);
        LocalDate previousEnd = previousStart.withDayOfMonth(previousStart.lengthOfMonth());

        BigDecimal currentIncome = transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                user.getId(), CategoryType.INCOME, currentStart, currentEnd);
        BigDecimal currentExpense = transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                user.getId(), CategoryType.EXPENSE, currentStart, currentEnd);

        BigDecimal previousIncome = transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                user.getId(), CategoryType.INCOME, previousStart, previousEnd);
        BigDecimal previousExpense = transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                user.getId(), CategoryType.EXPENSE, previousStart, previousEnd);

        List<TrendItemResponse> items = new ArrayList<>();

        items.add(buildTrendItem("Thu nhập", previousIncome, currentIncome));
        items.add(buildTrendItem("Chi tiêu", previousExpense, currentExpense));

        List<Object[]> currentCategoryStats = transactionRepository.getCategoryStatistics(
                user.getId(), currentStart, currentEnd);
        List<Object[]> previousCategoryStats = transactionRepository.getCategoryStatistics(
                user.getId(), previousStart, previousEnd);

        for (Object[] currentRow : currentCategoryStats) {
            String categoryName = (String) currentRow[1];
            BigDecimal currentAmount = (BigDecimal) currentRow[3];

            BigDecimal previousAmount = BigDecimal.ZERO;
            for (Object[] prevRow : previousCategoryStats) {
                if (prevRow[1].equals(categoryName)) {
                    previousAmount = (BigDecimal) prevRow[3];
                    break;
                }
            }

            items.add(buildTrendItem(categoryName, previousAmount, currentAmount));
        }

        items.sort((a, b) -> Double.compare(
                Math.abs(b.getChangePercentage()),
                Math.abs(a.getChangePercentage())
        ));

        List<String> suggestions = new ArrayList<>();
        BigDecimal diff = currentExpense.subtract(previousExpense);
        if (diff.compareTo(BigDecimal.ZERO) > 0) {
            suggestions.add("Chi tiêu tháng này tăng so với tháng trước. Hãy xem xét cắt giảm các khoản không cần thiết.");
        } else if (diff.compareTo(BigDecimal.ZERO) < 0) {
            suggestions.add("Chi tiêu tháng này giảm so với tháng trước. Hãy duy trì thói quen tốt này!");
        }

        if (currentExpense.compareTo(currentIncome) > 0) {
            suggestions.add("Bạn đang chi nhiều hơn thu. Hãy cân nhắc lập ngân sách chi tiêu hợp lý hơn.");
        }

        if (currentIncome.compareTo(BigDecimal.ZERO) == 0) {
            suggestions.add("Tháng này chưa có khoản thu nhập nào. Hãy cập nhật thu nhập để theo dõi tài chính chính xác.");
        }

        String summary = buildSummary(previousExpense, currentExpense, previousIncome, currentIncome);

        return TrendAnalysisResponse.builder()
                .summary(summary)
                .items(items)
                .suggestions(suggestions)
                .build();
    }

    private TrendItemResponse buildTrendItem(String label, BigDecimal previous, BigDecimal current) {
        double changePercentage = 0;
        int type = 2;

        if (previous.compareTo(BigDecimal.ZERO) > 0) {
            changePercentage = current.subtract(previous)
                    .multiply(BigDecimal.valueOf(100))
                    .divide(previous, 2, RoundingMode.HALF_UP)
                    .doubleValue();

            if (changePercentage > 5) {
                type = 0;
            } else if (changePercentage < -5) {
                type = 1;
            } else {
                type = 2;
            }
        } else if (current.compareTo(BigDecimal.ZERO) > 0) {
            type = 0;
            changePercentage = 100;
        }

        return TrendItemResponse.builder()
                .label(label)
                .changePercentage(changePercentage)
                .type(type)
                .build();
    }

    private String buildSummary(BigDecimal previousExpense, BigDecimal currentExpense,
                                 BigDecimal previousIncome, BigDecimal currentIncome) {
        StringBuilder sb = new StringBuilder();

        BigDecimal expenseDiff = currentExpense.subtract(previousExpense);
        BigDecimal incomeDiff = currentIncome.subtract(previousIncome);

        if (expenseDiff.compareTo(BigDecimal.ZERO) > 0) {
            sb.append("Chi tiêu tăng ");
            sb.append(expenseDiff.setScale(0, RoundingMode.HALF_UP));
            sb.append("₫ so với tháng trước. ");
        } else if (expenseDiff.compareTo(BigDecimal.ZERO) < 0) {
            sb.append("Chi tiêu giảm ");
            sb.append(expenseDiff.abs().setScale(0, RoundingMode.HALF_UP));
            sb.append("₫ so với tháng trước. ");
        } else {
            sb.append("Chi tiêu tương đương tháng trước. ");
        }

        if (incomeDiff.compareTo(BigDecimal.ZERO) > 0) {
            sb.append("Thu nhập tăng ");
            sb.append(incomeDiff.setScale(0, RoundingMode.HALF_UP));
            sb.append("₫. ");
        } else if (incomeDiff.compareTo(BigDecimal.ZERO) < 0) {
            sb.append("Thu nhập giảm ");
            sb.append(incomeDiff.abs().setScale(0, RoundingMode.HALF_UP));
            sb.append("₫. ");
        }

        return sb.toString();
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }
}
