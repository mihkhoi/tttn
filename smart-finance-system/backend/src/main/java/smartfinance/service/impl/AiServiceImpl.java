package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import smartfinance.config.AiServiceConfig;
import smartfinance.dto.request.AiClassificationRequest;
import smartfinance.dto.request.AiRetrainRequest;
import smartfinance.dto.request.BudgetRecommendationRequest;
import smartfinance.dto.request.ChatRequest;
import smartfinance.dto.request.SpendingInsightRequest;
import smartfinance.dto.request.SpendingPredictionRequest;
import smartfinance.dto.response.AiClassificationResponse;
import smartfinance.dto.response.AiRetrainResponse;
import smartfinance.dto.response.BudgetRecommendationResponse;
import smartfinance.dto.response.ChatResponse;
import smartfinance.dto.response.SpendingInsightResponse;
import smartfinance.dto.response.SpendingPredictionResponse;
import smartfinance.service.AiService;
import smartfinance.service.SpendingContextService;

@Service
@RequiredArgsConstructor
public class AiServiceImpl implements AiService {

    private final RestClient restClient;
    private final AiServiceConfig aiServiceConfig;
    private final SpendingContextService spendingContextService;

    @Override
    public AiClassificationResponse classifyTransaction(AiClassificationRequest request) {
        try {
            return restClient.post()
                    .uri(aiServiceConfig.getBaseUrl() + "/api/classify-transaction")
                    .body(request)
                    .retrieve()
                    .body(AiClassificationResponse.class);
        } catch (Exception ex) {
            AiClassificationResponse fallback = new AiClassificationResponse();
            fallback.setPredictedCategory(null);
            fallback.setPredictedType("EXPENSE");
            fallback.setConfidence(0.0);
            return fallback;
        }
    }

    @Override
    public ChatResponse chat(ChatRequest request) {
        try {
            return restClient.post()
                    .uri(aiServiceConfig.getBaseUrl() + "/api/chat")
                    .body(request)
                    .retrieve()
                    .body(ChatResponse.class);
        } catch (Exception ex) {
            ChatResponse fallback = new ChatResponse();
            fallback.setReply("Xin lỗi, AI service hiện không khả dụng. Vui lòng thử lại sau.");
            fallback.setConfidence(0.0);
            return fallback;
        }
    }

    @Override
    public ChatResponse chatWithContext(String email, ChatRequest request) {
        try {
            String context = spendingContextService.buildContext(email);
            String combined = request.getContext() != null && !request.getContext().isBlank()
                    ? request.getContext() + " | " + context
                    : context;
            ChatRequest enriched = new ChatRequest();
            enriched.setMessage(request.getMessage());
            enriched.setContext(combined);
            return restClient.post()
                    .uri(aiServiceConfig.getBaseUrl() + "/api/chat")
                    .body(enriched)
                    .retrieve()
                    .body(ChatResponse.class);
        } catch (Exception ex) {
            ChatResponse fallback = new ChatResponse();
            fallback.setReply("Xin lỗi, AI service hiện không khả dụng. Vui lòng thử lại sau.");
            fallback.setConfidence(0.0);
            return fallback;
        }
    }

    @Override
    public SpendingInsightResponse analyzeSpending(SpendingInsightRequest request) {
        try {
            return restClient.post()
                    .uri(aiServiceConfig.getBaseUrl() + "/api/spending-insights")
                    .body(request)
                    .retrieve()
                    .body(SpendingInsightResponse.class);
        } catch (Exception ex) {
            SpendingInsightResponse fallback = new SpendingInsightResponse();
            fallback.setInsights(java.util.List.of());
            return fallback;
        }
    }

    @Override
    public BudgetRecommendationResponse recommendBudget(BudgetRecommendationRequest request) {
        try {
            return restClient.post()
                    .uri(aiServiceConfig.getBaseUrl() + "/api/budget-recommendations")
                    .body(request)
                    .retrieve()
                    .body(BudgetRecommendationResponse.class);
        } catch (Exception ex) {
            BudgetRecommendationResponse fallback = new BudgetRecommendationResponse();
            fallback.setRecommendations(java.util.List.of());
            return fallback;
        }
    }

    @Override
    public AiRetrainResponse retrain(AiRetrainRequest request) {
        try {
            return restClient.post()
                    .uri(aiServiceConfig.getBaseUrl() + "/api/retrain")
                    .body(request)
                    .retrieve()
                    .body(AiRetrainResponse.class);
        } catch (Exception ex) {
            AiRetrainResponse fallback = new AiRetrainResponse();
            fallback.setStatus("ERROR");
            fallback.setMessage("Cannot connect to AI service");
            fallback.setTotalSamples(0);
            return fallback;
        }
    }

    @Override
    public SpendingPredictionResponse predictSpending(SpendingPredictionRequest request) {
        try {
            return restClient.post()
                    .uri(aiServiceConfig.getBaseUrl() + "/api/predict-spending")
                    .body(request)
                    .retrieve()
                    .body(SpendingPredictionResponse.class);
        } catch (Exception ex) {
            SpendingPredictionResponse fallback = new SpendingPredictionResponse();
            fallback.setPredictedAmounts(java.util.List.of());
            fallback.setLabels(java.util.List.of());
            return fallback;
        }
    }
}
