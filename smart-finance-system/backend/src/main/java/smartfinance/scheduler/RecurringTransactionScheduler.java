package smartfinance.scheduler;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import smartfinance.service.impl.RecurringTransactionServiceImpl;

@Component
@RequiredArgsConstructor
@Slf4j
public class RecurringTransactionScheduler {

    private final RecurringTransactionServiceImpl recurringTransactionService;

    @Scheduled(cron = "0 0 6 * * *")
    public void processRecurringTransactions() {
        log.info("Processing recurring transactions...");
        try {
            recurringTransactionService.processDueTransactions();
            log.info("Recurring transactions processed successfully");
        } catch (Exception e) {
            log.error("Failed to process recurring transactions", e);
        }
    }
}
