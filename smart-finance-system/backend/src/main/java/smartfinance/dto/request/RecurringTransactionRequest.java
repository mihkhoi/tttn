package smartfinance.dto.request;

import jakarta.validation.constraints.*;
import lombok.Getter;
import lombok.Setter;
import smartfinance.constant.RecurringFrequency;

import java.math.BigDecimal;
import java.time.LocalDate;

@Getter
@Setter
public class RecurringTransactionRequest {

    @NotNull(message = "Amount is required")
    @DecimalMin(value = "0.01", message = "Amount must be greater than 0")
    private BigDecimal amount;

    private String description;

    @NotNull(message = "Frequency is required")
    private RecurringFrequency frequency;

    @NotNull(message = "Next date is required")
    private LocalDate nextDate;

    private LocalDate endDate;

    @NotNull(message = "Category id is required")
    private Long categoryId;
}
