package smartfinance.dto.response;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class BudgetRecommendationResponse {

    private List<RecommendationDTO> recommendations;

    @Getter
    @Setter
    public static class RecommendationDTO {
        private String categoryName;
        private double suggestedLimit;
        private String reason;
    }
}
