package smartfinance.dto.response;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class SpendingInsightResponse {

    private List<InsightDTO> insights;

    @Getter
    @Setter
    public static class InsightDTO {
        private String type;
        private String title;
        private String description;
        private String severity;
    }
}
