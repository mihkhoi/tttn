from pydantic import BaseModel, Field


class TransactionClassificationRequest(BaseModel):
    description: str = Field(..., min_length=1, description="Transaction description")


class TransactionClassificationResponse(BaseModel):
    predictedCategory: str
    predictedType: str
    confidence: float
    matchedKeyword: str | None = None