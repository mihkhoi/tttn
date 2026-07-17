package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;

@Getter @Setter @AllArgsConstructor @Builder
public class DailySpendingResponse {
    private LocalDate date;
    private BigDecimal totalAmount;
    private long count;
}
