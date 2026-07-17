from pydantic import BaseModel, Field
from typing import List, Optional


class CategorySpending(BaseModel):
    categoryName: str
    currentAmount: float = 0
    previousAmount: float = 0
    averageSpending: float = 0


class SpendingInsightRequest(BaseModel):
    totalIncome: float
    totalExpense: float
    previousTotalExpense: float
    categories: List[CategorySpending] = Field(default_factory=list)


class SpendingInsight(BaseModel):
    type: str
    title: str
    description: str
    severity: str


class SpendingInsightResponse(BaseModel):
    insights: List[SpendingInsight]
