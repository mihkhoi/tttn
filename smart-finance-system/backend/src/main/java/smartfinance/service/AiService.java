package smartfinance.service;

import smartfinance.dto.request.*;
import smartfinance.dto.response.*;

public interface AiService {
    AiClassificationResponse classifyTransaction(AiClassificationRequest request);
    ChatResponse chat(ChatRequest request);
    ChatResponse chatWithContext(String email, ChatRequest request);
    SpendingInsightResponse analyzeSpending(SpendingInsightRequest request);
    BudgetRecommendationResponse recommendBudget(BudgetRecommendationRequest request);
    SpendingPredictionResponse predictSpending(SpendingPredictionRequest request);
    AiRetrainResponse retrain(AiRetrainRequest request);
}
