package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@Builder
public class TrendItemResponse {

    private String label;
    private double changePercentage;
    private int type;
}
