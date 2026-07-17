from pydantic import BaseModel
from typing import List


class SpendingPredictionRequest(BaseModel):
    monthly_amounts: List[float]
    months_ahead: int = 3


class SpendingPredictionResponse(BaseModel):
    predicted_amounts: List[float]
    labels: List[str]
    trend: str | None = None
    confidence: float | None = None
    avg_monthly: float | None = None
    trend_description: str | None = None
