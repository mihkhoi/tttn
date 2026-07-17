package smartfinance.dto.request;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter @Setter
public class SpendingPredictionRequest {
    private List<Double> monthlyAmounts;
    private int monthsAhead;
}
