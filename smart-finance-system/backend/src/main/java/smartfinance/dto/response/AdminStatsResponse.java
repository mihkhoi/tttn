package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@Builder
public class AdminStatsResponse {

    private long totalUsers;
    private long totalTransactions;
    private long totalCategories;
    private long totalBudgets;
    private long totalBankAccounts;
    private long totalRecurringTransactions;
    private long totalBankConnections;
}
