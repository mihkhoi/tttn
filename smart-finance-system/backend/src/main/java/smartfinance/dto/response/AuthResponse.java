package smartfinance.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@Builder
public class AuthResponse {

    private Long userId;
    private String fullName;
    private String email;
    private String role;
    private String accessToken;
    private String tokenType;
    private String message;
}