package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import smartfinance.constant.CategoryType;

import java.math.BigDecimal;

@Getter
@Setter
@AllArgsConstructor
@Builder
public class CategoryStatisticResponse {

    private Long categoryId;
    private String categoryName;
    private CategoryType categoryType;
    private BigDecimal totalAmount;
}