package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class BackupDataResponse {
    private List<TransactionResponse> transactions;
    private List<CategoryResponse> categories;
    private List<BudgetResponse> budgets;
    private List<RecurringTransactionResponse> recurringTransactions;
    private List<BankAccountResponse> bankAccounts;
}
