package smartfinance.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class SePayConfigRequest {
    @NotBlank(message = "API token không được để trống")
    private String apiToken;

    private String bankAccountNumber;
    private String bankName;
}
