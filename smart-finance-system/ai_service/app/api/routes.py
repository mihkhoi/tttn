from fastapi import APIRouter
from app.schemas.classification_schema import (
    TransactionClassificationRequest,
    TransactionClassificationResponse,
)
from app.services.classification_service import ClassificationService

router = APIRouter()

classification_service = ClassificationService()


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