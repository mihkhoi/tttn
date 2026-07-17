package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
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

@RestController
@RequestMapping("/api/ai")
@RequiredArgsConstructor
public class AiController {

    private final AiService aiService;

    @PostMapping("/classify")
    public AiClassificationResponse classifyTransaction(
            @Valid @RequestBody AiClassificationRequest request
    ) {
        return aiService.classifyTransaction(request);
    }

    @PostMapping("/chat")
    public ChatResponse chat(
            Authentication authentication,
            @Valid @RequestBody ChatRequest request
    ) {
        return aiService.chatWithContext(authentication.getName(), request);
    }

    @PostMapping("/spending-insights")
    public SpendingInsightResponse analyzeSpending(
            @Valid @RequestBody SpendingInsightRequest request
    ) {
        return aiService.analyzeSpending(request);
    }

    @PostMapping("/budget-recommendations")
    public BudgetRecommendationResponse recommendBudget(
            @Valid @RequestBody BudgetRecommendationRequest request
    ) {
        return aiService.recommendBudget(request);
    }

    @PostMapping("/retrain")
    public AiRetrainResponse retrain(
            @Valid @RequestBody AiRetrainRequest request
    ) {
        return aiService.retrain(request);
    }

    @PostMapping("/predict-spending")
    public SpendingPredictionResponse predictSpending(
            @Valid @RequestBody SpendingPredictionRequest request
    ) {
        return aiService.predictSpending(request);
    }
}
