package smartfinance.dto.response;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ChatResponse {

    private String reply;
    private Double confidence;
}
