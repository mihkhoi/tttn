package smartfinance.scheduler;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import smartfinance.constant.NotificationType;
import smartfinance.entity.Budget;
import smartfinance.entity.Notification;
import smartfinance.entity.Transaction;
import smartfinance.repository.BudgetRepository;
import smartfinance.repository.NotificationRepository;
import smartfinance.repository.TransactionRepository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Component
@RequiredArgsConstructor
@Slf4j
public class BudgetAlertScheduler {

    private final BudgetRepository budgetRepository;
    private final TransactionRepository transactionRepository;
    private final NotificationRepository notificationRepository;

    @Scheduled(cron = "0 0 7 * * *")
    @Transactional
    public void checkBudgetAlerts() {
        log.info("Checking budget alerts...");
        int currentMonth = LocalDate.now().getMonthValue();
        int currentYear = LocalDate.now().getYear();

        List<Budget> budgets = budgetRepository.findAll();
        for (Budget budget : budgets) {
            List<Transaction> transactions = transactionRepository
                    .findByUserIdAndMonthAndYearAndCategoryId(
                            budget.getUser().getId(), currentMonth, currentYear, budget.getCategory().getId());

            BigDecimal totalSpent = transactions.stream()
                    .map(Transaction::getAmount)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            if (totalSpent.compareTo(budget.getLimitAmount()) > 0) {
                Notification notification = Notification.builder()
                        .title("Cảnh báo ngân sách")
                        .message("Bạn đã chi " + totalSpent.setScale(0, java.math.RoundingMode.HALF_UP)
                                + "₫ cho " + budget.getCategory().getName()
                                + " (ngân sách: " + budget.getLimitAmount().setScale(0, java.math.RoundingMode.HALF_UP) + "₫)")
                        .type(NotificationType.BUDGET_ALERT)
                        .isRead(false)
                        .user(budget.getUser())
                        .build();
                notificationRepository.save(notification);
                log.info("Budget alert created for user {} on category {}",
                        budget.getUser().getEmail(), budget.getCategory().getName());
            }
        }
    }

    private BigDecimal formatAmount(BigDecimal amount) {
        return amount.setScale(0, java.math.RoundingMode.HALF_UP);
    }
}
