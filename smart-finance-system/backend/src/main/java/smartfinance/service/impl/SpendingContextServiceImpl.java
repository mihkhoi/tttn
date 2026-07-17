package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import smartfinance.constant.CategoryType;
import smartfinance.entity.User;
import smartfinance.repository.*;
import smartfinance.service.SpendingContextService;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class SpendingContextServiceImpl implements SpendingContextService {

    private final UserRepository userRepository;
    private final TransactionRepository transactionRepository;
    private final BudgetRepository budgetRepository;
    private final BankAccountRepository bankAccountRepository;

    @Override
    public String buildContext(String email) {
        User user = getUserByEmail(email);
        Long uid = user.getId();

        var now = LocalDate.now();
        var monthStart = now.withDayOfMonth(1);
        var monthEnd = monthStart.withDayOfMonth(monthStart.lengthOfMonth());

        BigDecimal income = transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                uid, CategoryType.INCOME, monthStart, monthEnd);
        BigDecimal expense = transactionRepository.sumAmountByUserIdAndTypeAndDateRange(
                uid, CategoryType.EXPENSE, monthStart, monthEnd);

        Long txCount = transactionRepository.countByUserIdAndDateRange(uid, monthStart, monthEnd);

        BigDecimal balance = bankAccountRepository.sumBalanceByUserId(uid);
        int budgetCount = budgetRepository.findByUserIdOrderByCreatedAtDesc(uid).size();

        List<Object[]> catStats = transactionRepository.getCategoryStatistics(uid, monthStart, monthEnd);

        StringBuilder ctx = new StringBuilder();
        ctx.append("Thong tin tai chinh thang ").append(now.getMonthValue()).append("/").append(now.getYear()).append(": ");
        ctx.append("Thu nhap: ").append(income.setScale(0, RoundingMode.HALF_UP)).append(" VND. ");
        ctx.append("Chi tieu: ").append(expense.setScale(0, RoundingMode.HALF_UP)).append(" VND. ");
        ctx.append("So du ngan hang: ").append(balance.setScale(0, RoundingMode.HALF_UP)).append(" VND. ");
        ctx.append("So giao dich: ").append(txCount).append(". ");
        ctx.append("So ngan sach: ").append(budgetCount).append(".");

        if (!catStats.isEmpty()) {
            ctx.append(" Chi tieu theo danh muc: ");
            int count = 0;
            for (Object[] row : catStats) {
                String catName = (String) row[1];
                String catType = ((CategoryType) row[2]).name();
                BigDecimal amount = (BigDecimal) row[3];
                if ("EXPENSE".equals(catType) && amount.compareTo(BigDecimal.ZERO) > 0) {
                    if (count > 0) ctx.append(", ");
                    ctx.append(catName).append(": ").append(amount.setScale(0, RoundingMode.HALF_UP)).append(" VND");
                    count++;
                    if (count >= 3) break;
                }
            }
            ctx.append(".");
        }

        return ctx.toString();
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }
}
