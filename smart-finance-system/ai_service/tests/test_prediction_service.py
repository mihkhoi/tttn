import pytest
from app.services.prediction_service import PredictionService


@pytest.fixture
def service():
    return PredictionService()


class TestPredictionService:
    def test_predict_empty_data(self, service):
        resp = service.predict([], 3)
        assert resp["predicted_amounts"] == [0, 0, 0]
        assert resp["trend"] == "unknown"
        assert resp["confidence"] == 0

    def test_predict_single_month(self, service):
        resp = service.predict([1000000], 2)
        assert resp["predicted_amounts"] == [1000000, 1000000]
        assert resp["trend"] == "flat"

    def test_predict_upward_trend(self, service):
        resp = service.predict([1000000, 2000000, 3000000], 2)
        assert resp["trend"] == "up"
        assert len(resp["predicted_amounts"]) == 2
        assert resp["predicted_amounts"][0] > 3000000

    def test_predict_downward_trend(self, service):
        resp = service.predict([3000000, 2000000, 1000000], 2)
        assert resp["trend"] == "down"
        assert len(resp["predicted_amounts"]) == 2

    def test_predict_flat_trend(self, service):
        resp = service.predict([2000000, 2000000, 2000000], 3)
        assert resp["trend"] == "flat"

    def test_predict_labels(self, service):
        resp = service.predict([1000000, 2000000], 3)
        assert resp["labels"] == ["Tháng 1", "Tháng 2", "Tháng 3"]

    def test_predict_no_negative_values(self, service):
        resp = service.predict([1000000, 500000], 3)
        for v in resp["predicted_amounts"]:
            assert v >= 0

    def test_predict_avg_monthly(self, service):
        resp = service.predict([1000000, 2000000, 3000000], 2)
        assert resp["avg_monthly"] == 2000000

    def test_predict_confidence_range(self, service):
        resp = service.predict([1000000, 2000000, 3000000, 4000000], 2)
        assert 0 <= resp["confidence"] <= 0.95

    def test_predict_trend_description_up(self, service):
        resp = service.predict([1000000, 2000000, 3000000], 2)
        assert "tăng" in resp["trend_description"]

    def test_predict_trend_description_down(self, service):
        resp = service.predict([3000000, 2000000, 1000000], 2)
        assert "giảm" in resp["trend_description"]

    def test_predict_three_months_ahead(self, service):
        amounts = [5000000, 5200000, 5100000, 5300000, 5400000]
        resp = service.predict(amounts, 3)
        assert len(resp["predicted_amounts"]) == 3
