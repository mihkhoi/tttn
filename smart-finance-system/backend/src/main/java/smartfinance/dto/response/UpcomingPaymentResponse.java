package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;

@Getter @Setter @AllArgsConstructor @Builder
public class UpcomingPaymentResponse {
    private Long id;
    private String type;
    private String name;
    private BigDecimal amount;
    private LocalDate dueDate;
    private int daysRemaining;
}
