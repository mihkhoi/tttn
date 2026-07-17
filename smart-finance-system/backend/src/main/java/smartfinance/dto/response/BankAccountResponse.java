package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BankAccountResponse {

    private Long id;
    private String accountName;
    private String accountNumber;
    private String bankName;
    private BigDecimal balance;
    private boolean isDefault;
    private LocalDateTime createdAt;
}
