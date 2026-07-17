import pytest
from fastapi.testclient import TestClient
from app.main import app


@pytest.fixture
def client():
    return TestClient(app)


class TestAPIRoutes:
    def test_health_check(self, client):
        resp = client.get("/health")
        assert resp.status_code == 200
        data = resp.json()
        assert data["status"] == "OK"
        assert data["message"] == "AI service is running"

    def test_classify_transaction(self, client):
        resp = client.post("/api/classify-transaction", json={"description": "ăn sáng bánh mì"})
        assert resp.status_code == 200
        data = resp.json()
        assert "predictedCategory" in data
        assert "predictedType" in data
        assert "confidence" in data

    def test_classify_transaction_invalid(self, client):
        resp = client.post("/api/classify-transaction", json={"description": ""})
        assert resp.status_code == 422

    def test_chat_endpoint(self, client):
        resp = client.post("/api/chat", json={"message": "xin chào"})
        assert resp.status_code == 200
        data = resp.json()
        assert "reply" in data
        assert "confidence" in data

    def test_chat_with_context(self, client):
        resp = client.post("/api/chat", json={
            "message": "chi tiêu tháng này",
            "context": "Thu nhập: 10,000,000₫",
        })
        assert resp.status_code == 200

    def test_spending_insights(self, client):
        resp = client.post("/api/spending-insights", json={
            "totalIncome": 10000000,
            "totalExpense": 5000000,
            "previousTotalExpense": 4000000,
            "categories": [],
        })
        assert resp.status_code == 200
        data = resp.json()
        assert "insights" in data

    def test_budget_recommendations(self, client):
        resp = client.post("/api/budget-recommendations", json={
            "totalIncome": 10000000,
            "totalExpense": 5000000,
            "categories": [],
        })
        assert resp.status_code == 200
        data = resp.json()
        assert "recommendations" in data

    def test_predict_spending(self, client):
        resp = client.post("/api/predict-spending", json={
            "monthly_amounts": [1000000, 2000000, 3000000],
            "months_ahead": 2,
        })
        assert resp.status_code == 200
        data = resp.json()
        assert "predicted_amounts" in data
        assert "labels" in data
        assert "trend" in data

    def test_predict_spending_invalid(self, client):
        resp = client.post("/api/predict-spending", json={})
        assert resp.status_code == 422

    def test_retrain_endpoint(self, client):
        resp = client.post("/api/retrain", json={
            "examples": [
                {"description": "test", "category": "Ăn uống", "type": "EXPENSE"},
            ],
        })
        assert resp.status_code == 200
        data = resp.json()
        assert data["status"] == "OK"
