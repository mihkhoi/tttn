from fastapi import APIRouter
from app.schemas.classification_schema import (
    TransactionClassificationRequest,
    TransactionClassificationResponse,
    RetrainRequest,
)
from app.schemas.chat_schema import ChatRequest, ChatResponse
from app.schemas.insight_schema import (
    SpendingInsightRequest,
    SpendingInsightResponse,
)
from app.schemas.budget_schema import (
    BudgetRecommendationRequest,
    BudgetRecommendationResponse,
)
from app.schemas.prediction_schema import (
    SpendingPredictionRequest,
    SpendingPredictionResponse,
)
from app.services.classification_service import ClassificationService
from app.services.chat_service import ChatService
from app.services.insight_service import InsightService
from app.services.budget_service import BudgetService
from app.services.prediction_service import PredictionService

router = APIRouter()

classification_service = ClassificationService()
chat_service = ChatService()
insight_service = InsightService()
budget_service = BudgetService()
prediction_service = PredictionService()


@router.get("/health")
def health_check():
    return {
        "status": "OK",
        "message": "AI service is running",
    }


@router.post(
    "/api/classify-transaction",
    response_model=TransactionClassificationResponse,
)
def classify_transaction(request: TransactionClassificationRequest):
    return classification_service.classify(request)


@router.post("/api/retrain")
def retrain_model(request: RetrainRequest):
    return classification_service.retrain(request)


@router.post("/api/chat", response_model=ChatResponse)
def chat(request: ChatRequest):
    return chat_service.chat(request.message, request.context)


@router.post("/api/spending-insights", response_model=SpendingInsightResponse)
def spending_insights(request: SpendingInsightRequest):
    return insight_service.analyze(request)


@router.post("/api/budget-recommendations", response_model=BudgetRecommendationResponse)
def budget_recommendations(request: BudgetRecommendationRequest):
    return budget_service.recommend(request)


@router.post("/api/predict-spending", response_model=SpendingPredictionResponse)
def predict_spending(request: SpendingPredictionRequest):
    return prediction_service.predict(request.monthly_amounts, request.months_ahead)
