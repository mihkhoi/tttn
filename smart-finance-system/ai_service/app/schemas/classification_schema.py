from pydantic import BaseModel, Field
from typing import List


class TransactionClassificationRequest(BaseModel):
    description: str = Field(..., min_length=1, description="Transaction description")


class TransactionClassificationResponse(BaseModel):
    predictedCategory: str
    predictedType: str
    confidence: float
    matchedKeyword: str | None = None


class RetrainExample(BaseModel):
    description: str = Field(..., min_length=1)
    category: str = Field(..., min_length=1)
    type: str = Field(..., pattern="^(INCOME|EXPENSE)$")


class RetrainRequest(BaseModel):
    examples: List[RetrainExample] = Field(..., min_length=1)
