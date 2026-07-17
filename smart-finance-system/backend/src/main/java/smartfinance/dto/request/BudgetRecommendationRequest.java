package smartfinance.dto.request;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class BudgetRecommendationRequest {

    private double totalIncome;
    private List<CategorySpendingHistory> categories;

    @Getter
    @Setter
    public static class CategorySpendingHistory {
        private String categoryName;
        private double averageSpending;
        private double maxSpending;
    }
}
