package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RecurringTransactionResponse {

    private Long id;
    private BigDecimal amount;
    private String description;
    private String frequency;
    private LocalDate nextDate;
    private LocalDate endDate;
    private boolean isActive;
    private Long categoryId;
    private String categoryName;
    private String categoryType;
    private LocalDateTime createdAt;
}
