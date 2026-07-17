package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import java.time.LocalDateTime;

@Getter @Setter @AllArgsConstructor @Builder
public class SePayConfigResponse {
    private Long id;
    private String apiToken;
    private String bankAccountNumber;
    private String bankName;
    private String lastSync;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
