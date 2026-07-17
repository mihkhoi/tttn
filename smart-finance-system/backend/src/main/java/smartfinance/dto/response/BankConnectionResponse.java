package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Getter @Setter @AllArgsConstructor @Builder
public class BankConnectionResponse {
    private Long id;
    private String bankCode;
    private String bankName;
    private String accountNumber;
    private String accountName;
    private boolean connected;
    private LocalDateTime lastSync;
    private LocalDateTime createdAt;
}
