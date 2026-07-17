package smartfinance.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class AiRetrainRequest {

    @NotNull
    @Size(min = 1)
    private List<@Valid RetrainExample> examples;

    @Getter
    @Setter
    public static class RetrainExample {
        @NotBlank
        private String description;

        @NotBlank
        private String category;

        @NotBlank
        @Pattern(regexp = "^(INCOME|EXPENSE)$")
        private String type;
    }
}
