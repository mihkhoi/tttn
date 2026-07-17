package smartfinance.dto.response;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class AiRetrainResponse {
    private String status;
    private String message;
    private int totalSamples;
}
