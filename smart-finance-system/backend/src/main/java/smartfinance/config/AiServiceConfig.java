package smartfinance.config;

import lombok.Getter;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;

@Getter
@Configuration
public class AiServiceConfig {

    @Value("${app.ai.base-url}")
    private String baseUrl;
}