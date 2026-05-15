package smartfinance.dto.response;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class AiClassificationResponse {

    private String predictedCategory;
    private String predictedType;
    private Double confidence;
    private String matchedKeyword;
}