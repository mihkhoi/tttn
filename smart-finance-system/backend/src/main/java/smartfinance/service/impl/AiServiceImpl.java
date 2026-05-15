package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import smartfinance.config.AiServiceConfig;
import smartfinance.dto.request.AiClassificationRequest;
import smartfinance.dto.response.AiClassificationResponse;
import smartfinance.service.AiService;

@Service
@RequiredArgsConstructor
public class AiServiceImpl implements AiService {

    private final RestClient restClient;
    private final AiServiceConfig aiServiceConfig;

    @Override
    public AiClassificationResponse classifyTransaction(AiClassificationRequest request) {
        try {
            return restClient.post()
                    .uri(aiServiceConfig.getBaseUrl() + "/api/classify-transaction")
                    .body(request)
                    .retrieve()
                    .body(AiClassificationResponse.class);
        } catch (Exception ex) {
            throw new RuntimeException("Cannot connect to AI service");
        }
    }
}