package smartfinance.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class AiClassificationRequest {

    @NotBlank(message = "Description is required")
    private String description;
}