import os
import pytest
from app.schemas.insight_schema import (
    SpendingInsightRequest,
    CategorySpending,
)
from app.services.insight_service import InsightService


@pytest.fixture
def service(monkeypatch):
    monkeypatch.setenv("OPENROUTER_API_KEY", "")
    return InsightService()


class TestInsightService:
    def test_overspend_insight(self, service):
        req = SpendingInsightRequest(
            totalIncome=5000000,
            totalExpense=7000000,
            previousTotalExpense=4000000,
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "overspend" in types

    def test_spike_insight(self, service):
        req = SpendingInsightRequest(
            totalIncome=10000000,
            totalExpense=7000000,
            previousTotalExpense=4000000,
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "spike" in types

    def test_good_decrease_insight(self, service):
        req = SpendingInsightRequest(
            totalIncome=10000000,
            totalExpense=3000000,
            previousTotalExpense=5000000,
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "good" in types

    def test_stable_insight(self, service):
        req = SpendingInsightRequest(
            totalIncome=10000000,
            totalExpense=5000000,
            previousTotalExpense=5100000,
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "stable" in types

    def test_savings_good(self, service):
        req = SpendingInsightRequest(
            totalIncome=10000000,
            totalExpense=5000000,
            previousTotalExpense=6000000,
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "savings_good" in types

    def test_savings_ok(self, service):
        req = SpendingInsightRequest(
            totalIncome=10000000,
            totalExpense=8000000,
            previousTotalExpense=7000000,
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "savings_ok" in types

    def test_savings_bad(self, service):
        req = SpendingInsightRequest(
            totalIncome=5000000,
            totalExpense=7000000,
            previousTotalExpense=6000000,
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "savings_bad" in types or "overspend" in types

    def test_category_spike(self, service):
        req = SpendingInsightRequest(
            totalIncome=10000000,
            totalExpense=5000000,
            previousTotalExpense=3000000,
            categories=[
                CategorySpending(
                    categoryName="Ăn uống",
                    currentAmount=3000000,
                    previousAmount=1000000,
                    averageSpending=1500000,
                )
            ],
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "category_spike" in types

    def test_no_data_insight(self, service):
        req = SpendingInsightRequest(
            totalIncome=0,
            totalExpense=0,
            previousTotalExpense=0,
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "no_data" in types

    def test_stable_insight_same_expense(self, service):
        req = SpendingInsightRequest(
            totalIncome=10000000,
            totalExpense=5000000,
            previousTotalExpense=5000000,
        )
        resp = service.analyze(req)
        types = [i.type for i in resp.insights]
        assert "stable" in types

    def test_severity_high_for_overspend(self, service):
        req = SpendingInsightRequest(
            totalIncome=5000000,
            totalExpense=8000000,
            previousTotalExpense=4000000,
        )
        resp = service.analyze(req)
        overspend = [i for i in resp.insights if i.type == "overspend"]
        if overspend:
            assert overspend[0].severity == "high"
