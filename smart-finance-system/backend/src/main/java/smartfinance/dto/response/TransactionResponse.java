package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import smartfinance.constant.CategoryType;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TransactionResponse {

    private Long id;
    private BigDecimal amount;
    private String description;
    private LocalDate transactionDate;

    private Long categoryId;
    private String categoryName;
    private CategoryType type;

    private Long bankAccountId;
    private String bankAccountName;

    private String currency;

    private java.math.BigDecimal exchangeRate;

    private LocalDateTime createdAt;
}