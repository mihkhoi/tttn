import os
import pytest
from app.services.chat_service import ChatService


@pytest.fixture
def service(monkeypatch):
    monkeypatch.setenv("OPENROUTER_API_KEY", "")
    return ChatService()


class TestChatService:
    def test_chat_tiet_kiem(self, service):
        resp = service.chat("làm sao để tiết kiệm tiền")
        assert "tiết kiệm" in resp["reply"].lower()
        assert resp["confidence"] > 0.5

    def test_chat_quan_ly(self, service):
        resp = service.chat("cách quản lý tài chính")
        assert "quản lý" in resp["reply"].lower()
        assert resp["confidence"] > 0.5

    def test_chat_chi_tieu(self, service):
        resp = service.chat("tôi đã chi bao nhiêu tháng này")
        assert "chi tiêu" in resp["reply"].lower() or "Dashboard" in resp["reply"]
        assert resp["confidence"] > 0.5

    def test_chat_thu_nhap(self, service):
        resp = service.chat("thu nhập tháng này")
        assert "thu nhập" in resp["reply"].lower()

    def test_chat_ngan_sach(self, service):
        resp = service.chat("ngân sách")
        assert "Ngân sách" in resp["reply"]

    def test_chat_nhiem_vu(self, service):
        resp = service.chat("nhiệm vụ tiết kiệm")
        assert "Nhiệm vụ" in resp["reply"]

    def test_chat_bao_cao(self, service):
        resp = service.chat("báo cáo tài chính")
        assert "báo cáo" in resp["reply"].lower() or "Dashboard" in resp["reply"]

    def test_chat_phan_loai(self, service):
        resp = service.chat("phân loại giao dịch")
        assert "phân loại" in resp["reply"].lower()

    def test_chat_greeting(self, service):
        resp = service.chat("xin chào")
        assert "chào" in resp["reply"].lower()

    def test_chat_cam_on(self, service):
        resp = service.chat("cảm ơn bạn")
        assert "cảm ơn" in resp["reply"].lower() or "Không có gì" in resp["reply"]

    def test_chat_tinh_nang(self, service):
        resp = service.chat("ứng dụng có những tính năng gì")
        assert "tính năng" in resp["reply"].lower()

    def test_chat_huong_dan(self, service):
        resp = service.chat("hướng dẫn sử dụng")
        assert "hướng dẫn" in resp["reply"].lower() or "Smart Finance" in resp["reply"]

    def test_chat_no(self, service):
        resp = service.chat("cách trả nợ")
        assert "nợ" in resp["reply"].lower()

    def test_chat_dau_tu(self, service):
        resp = service.chat("nên đầu tư gì")
        assert "đầu tư" in resp["reply"].lower()

    def test_chat_unknown(self, service):
        resp = service.chat("xyzabc123 unknown")
        assert resp["confidence"] == 0.3
        assert "Xin lỗi" in resp["reply"]

    def test_chat_with_context(self, service):
        resp = service.chat("chi tiêu tháng này", context="Thu nhập: 10,000,000₫, Chi tiêu: 5,000,000₫")
        assert resp["confidence"] > 0

    def test_chat_english_tiet_kiem(self, service):
        resp = service.chat("how to save money")
        assert resp["confidence"] > 0
