package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@Builder
public class TrendAnalysisResponse {

    private String summary;
    private List<TrendItemResponse> items;
    private List<String> suggestions;
}
