package smartfinance.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;

@Getter
@Setter
public class BankAccountRequest {

    @NotBlank(message = "Account name is required")
    private String accountName;

    private String accountNumber;

    private String bankName;

    @NotNull(message = "Balance is required")
    private BigDecimal balance;

    private boolean isDefault;
}
