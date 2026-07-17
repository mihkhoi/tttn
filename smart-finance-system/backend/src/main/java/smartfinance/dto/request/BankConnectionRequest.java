package smartfinance.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class BankConnectionRequest {
    @NotBlank
    private String bankCode;
    @NotBlank
    private String bankName;
    private String accountNumber;
    private String accountName;
}
