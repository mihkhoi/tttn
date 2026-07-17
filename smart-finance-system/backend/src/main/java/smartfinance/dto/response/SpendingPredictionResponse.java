package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter @Setter @AllArgsConstructor @NoArgsConstructor @Builder
public class SpendingPredictionResponse {
    private List<Double> predictedAmounts;
    private List<String> labels;
    private String trend;
    private Double confidence;
    private Double avgMonthly;
    private String trendDescription;
}
