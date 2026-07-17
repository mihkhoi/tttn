package smartfinance.dto.request;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class SpendingInsightRequest {

    private double totalIncome;
    private double totalExpense;
    private double previousTotalExpense;
    private List<CategorySpendingDTO> categories;

    @Getter
    @Setter
    public static class CategorySpendingDTO {
        private String categoryName;
        private double currentAmount;
        private double previousAmount;
    }
}
