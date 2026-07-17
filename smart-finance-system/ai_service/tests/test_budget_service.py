import pytest
from app.schemas.budget_schema import (
    BudgetRecommendationRequest,
    CategorySpendingHistory,
)
from app.services.budget_service import BudgetService


@pytest.fixture
def service():
    return BudgetService()


class TestBudgetService:
    def test_recommend_with_income(self, service):
        req = BudgetRecommendationRequest(
            totalIncome=10000000,
            totalExpense=6000000,
            categories=[
                CategorySpendingHistory(
                    categoryName="Ăn uống",
                    averageSpending=2000000,
                    maxSpending=3000000,
                    currentAmount=1500000,
                ),
                CategorySpendingHistory(
                    categoryName="Nhà ở",
                    averageSpending=3000000,
                    maxSpending=3500000,
                    currentAmount=2500000,
                ),
            ],
        )
        resp = service.recommend(req)
        assert len(resp.recommendations) > 0
        names = [r.categoryName for r in resp.recommendations]
        assert "Tiết kiệm" in names

    def test_recommend_priority_order(self, service):
        req = BudgetRecommendationRequest(
            totalIncome=20000000,
            totalExpense=10000000,
            categories=[
                CategorySpendingHistory(categoryName="Mua sắm", averageSpending=1000000, maxSpending=2000000),
                CategorySpendingHistory(categoryName="Nhà ở", averageSpending=5000000, maxSpending=6000000),
            ],
        )
        resp = service.recommend(req)
        names = [r.categoryName for r in resp.recommendations]
        nha_o_idx = names.index("Nhà ở")
        mua_sam_idx = names.index("Mua sắm")
        assert nha_o_idx < mua_sam_idx

    def test_recommend_empty_categories(self, service):
        req = BudgetRecommendationRequest(
            totalIncome=10000000,
            totalExpense=0,
            categories=[],
        )
        resp = service.recommend(req)
        assert len(resp.recommendations) >= 1

    def test_recommend_zero_income(self, service):
        req = BudgetRecommendationRequest(totalIncome=0, totalExpense=0, categories=[])
        resp = service.recommend(req)
        assert len(resp.recommendations) == 0 or resp.recommendations[0].suggestedLimit == 0

    def test_recommend_suggested_limit_positive(self, service):
        req = BudgetRecommendationRequest(
            totalIncome=15000000,
            totalExpense=8000000,
            categories=[
                CategorySpendingHistory(
                    categoryName="Ăn uống",
                    averageSpending=2000000,
                    maxSpending=3000000,
                    currentAmount=1500000,
                ),
            ],
        )
        resp = service.recommend(req)
        for r in resp.recommendations:
            assert r.suggestedLimit >= 0

    def test_recommend_reason_not_empty(self, service):
        req = BudgetRecommendationRequest(
            totalIncome=10000000,
            totalExpense=5000000,
            categories=[
                CategorySpendingHistory(categoryName="Ăn uống", averageSpending=2000000, maxSpending=3000000, currentAmount=1800000),
            ],
        )
        resp = service.recommend(req)
        for r in resp.recommendations:
            assert len(r.reason) > 0
