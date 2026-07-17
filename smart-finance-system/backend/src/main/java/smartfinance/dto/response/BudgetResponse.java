package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import smartfinance.constant.CategoryType;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BudgetResponse {

    private Long id;

    private BigDecimal limitAmount;
    private BigDecimal spentAmount;
    private BigDecimal remainingAmount;
    private Double usedPercentage;
    private Boolean exceeded;

    private Integer year;
    private Integer month;

    private Long categoryId;
    private String categoryName;
    private CategoryType categoryType;

    private LocalDateTime createdAt;
}