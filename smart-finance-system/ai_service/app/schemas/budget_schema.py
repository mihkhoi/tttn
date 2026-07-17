from pydantic import BaseModel, Field
from typing import List


class CategorySpendingHistory(BaseModel):
    categoryName: str
    averageSpending: float = 0
    maxSpending: float = 0
    currentAmount: float = 0

class BudgetRecommendationRequest(BaseModel):
    totalIncome: float = 0
    totalExpense: float = 0
    categories: List[CategorySpendingHistory] = Field(default_factory=list)


class BudgetRecommendation(BaseModel):
    categoryName: str
    suggestedLimit: float
    reason: str


class BudgetRecommendationResponse(BaseModel):
    recommendations: List[BudgetRecommendation]
