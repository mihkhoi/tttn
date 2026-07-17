import pytest
from app.schemas.classification_schema import (
    TransactionClassificationRequest,
    RetrainRequest,
    RetrainExample,
)
from app.services.classification_service import ClassificationService


@pytest.fixture
def service():
    return ClassificationService()


class TestClassificationService:
    def test_classify_luong_keyword(self, service):
        req = TransactionClassificationRequest(description="Nhận lương tháng 7")
        resp = service.classify(req)
        assert resp.predictedCategory == "Lương"
        assert resp.predictedType == "INCOME"
        assert resp.confidence == 0.95

    def test_classify_an_uong_keyword(self, service):
        req = TransactionClassificationRequest(description="ăn sáng bánh mì")
        resp = service.classify(req)
        assert resp.predictedCategory == "Ăn uống"
        assert resp.predictedType == "EXPENSE"
        assert resp.confidence == 0.95

    def test_classify_di_lai_keyword(self, service):
        req = TransactionClassificationRequest(description="đổ xăng xe")
        resp = service.classify(req)
        assert resp.predictedCategory == "Đi lại"
        assert resp.predictedType == "EXPENSE"
        assert resp.matchedKeyword is not None

    def test_classify_mua_sam_keyword(self, service):
        req = TransactionClassificationRequest(description="shopee đặt hàng")
        resp = service.classify(req)
        assert resp.predictedCategory == "Mua sắm"

    def test_classify_nha_o_keyword(self, service):
        req = TransactionClassificationRequest(description="tiền trọ tháng 6")
        resp = service.classify(req)
        assert resp.predictedCategory == "Nhà ở"

    def test_classify_hoc_tap_keyword(self, service):
        req = TransactionClassificationRequest(description="đóng học phí")
        resp = service.classify(req)
        assert resp.predictedCategory == "Học tập"

    def test_classify_giai_tri_keyword(self, service):
        req = TransactionClassificationRequest(description="xem phim")
        resp = service.classify(req)
        assert resp.predictedCategory == "Giải trí"

    def test_classify_suc_khoe_keyword(self, service):
        req = TransactionClassificationRequest(description="khám bệnh")
        resp = service.classify(req)
        assert resp.predictedCategory == "Sức khỏe"

    def test_classify_ml_fallback(self, service):
        req = TransactionClassificationRequest(description="ăn sáng")
        resp = service.classify(req)
        assert resp.predictedCategory is not None
        assert resp.predictedType in ("INCOME", "EXPENSE")
        assert 0 <= resp.confidence <= 1

    def test_classify_case_insensitive(self, service):
        req = TransactionClassificationRequest(description="NETFLIX")
        resp = service.classify(req)
        assert resp.predictedCategory == "Giải trí"

    def test_retrain(self, service):
        examples = [
            RetrainExample(description="test income", category="Lương", type="INCOME"),
            RetrainExample(description="test expense", category="Ăn uống", type="EXPENSE"),
        ]
        req = RetrainRequest(examples=examples)
        resp = service.retrain(req)
        assert resp["status"] == "OK"
        assert resp["total_samples"] == 2
