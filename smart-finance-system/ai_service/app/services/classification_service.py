import os
import json
import logging
import urllib.request
import urllib.error

from app.models.classifier import TransactionClassifier
from app.schemas.classification_schema import (
    TransactionClassificationRequest,
    TransactionClassificationResponse,
    RetrainRequest,
)


CATEGORY_KEYWORDS = {
    "Lương": ["lương", "salary", "thưởng", "bonus", "thu nhập", "freelance", "hoa hồng", "commission", "cổ tức"],
    "Ăn uống": ["ăn sáng", "ăn trưa", "ăn tối", "cơm", "phở", "bún", "bánh mì", "trà sữa", "cafe",
                 "cà phê", "đồ ăn", "thức ăn", "restaurant", "food", "grab food", "shopeefood",
                 "ăn vặt", "ăn nhậu", "tiệc", "lẩu", "pizza", "sushi"],
    "Đi lại": ["đổ xăng", "xăng xe", "grab", "taxi", "xe buýt", "gửi xe", "vé xe", "bảo dưỡng",
                "sửa xe", "đi lại", "thay nhớt", "rửa xe", "tàu", "máy bay"],
    "Mua sắm": ["mua sắm", "mua quần áo", "mua giày", "shopee", "lazada", "tiki", "shopping",
                 "mỹ phẩm", "đi chợ"],
    "Nhà ở": ["tiền trọ", "thuê nhà", "tiền điện", "tiền nước", "internet", "wifi", "chung cư",
               "sửa nhà", "cước", "hóa đơn điện", "hóa đơn nước"],
    "Học tập": ["học phí", "khóa học", "mua sách", "học thêm", "học lái xe", "lệ phí thi", "course"],
    "Giải trí": ["xem phim", "netflix", "du lịch", "karaoke", "concert", "tập gym", "yoga",
                  "vé concert", "spotify", "game"],
    "Sức khỏe": ["khám bệnh", "mua thuốc", "bệnh viện", "khám sức khỏe", "bảo hiểm y tế",
                  "nha khoa", "xét nghiệm"],
}

EXPENSE_CATEGORIES = {"Ăn uống", "Đi lại", "Mua sắm", "Nhà ở", "Học tập", "Giải trí", "Sức khỏe"}
INCOME_CATEGORIES = {"Lương"}


class ClassificationService:
    def __init__(self):
        self.classifier = TransactionClassifier.load()
        self.api_key = os.environ.get("OPENROUTER_API_KEY")

    def _call_llm(self, prompt: str) -> str | None:
        if not self.api_key:
            return None
        try:
            data = json.dumps({
                "model": "openai/gpt-3.5-turbo",
                "messages": [{"role": "user", "content": prompt}],
                "max_tokens": 50,
            }).encode()
            req = urllib.request.Request(
                "https://openrouter.ai/api/v1/chat/completions",
                data=data,
                headers={
                    "Authorization": f"Bearer {self.api_key}",
                    "Content-Type": "application/json",
                    "HTTP-Referer": "http://localhost:8081",
                },
            )
            with urllib.request.urlopen(req, timeout=10) as resp:
                result = json.loads(resp.read().decode())
                return result["choices"][0]["message"]["content"].strip()
        except Exception:
            return None

    def classify(self, request: TransactionClassificationRequest) -> TransactionClassificationResponse:
        text = request.description.lower().strip()
        words = set(text.split())

        for cat, keywords in CATEGORY_KEYWORDS.items():
            for kw in keywords:
                if kw in text and (len(kw) >= 4 or kw in words):
                    cat_type = "INCOME" if cat in INCOME_CATEGORIES else "EXPENSE"
                    return TransactionClassificationResponse(
                        predictedCategory=cat,
                        predictedType=cat_type,
                        confidence=0.95,
                        matchedKeyword=kw,
                    )

        result = self.classifier.predict(request.description)

        confidence = result["confidence"]
        predicted_category = result["predictedCategory"]
        predicted_type = result["predictedType"]

        if confidence < 0.6 and self.api_key:
            prompt = (
                f"Phan loai giao dich tai chinh sau vao mot trong cac danh muc: "
                f"{', '.join(CATEGORY_KEYWORDS.keys())}. "
                f"Mo ta: '{request.description}'. "
                f"Chi tra loi duy nhat ten danh muc, khong giai thich."
            )
            llm_cat = self._call_llm(prompt)
            if llm_cat and llm_cat in CATEGORY_KEYWORDS:
                predicted_category = llm_cat
                predicted_type = "INCOME" if llm_cat in INCOME_CATEGORIES else "EXPENSE"
                confidence = 0.85

        return TransactionClassificationResponse(
            predictedCategory=predicted_category,
            predictedType=predicted_type,
            confidence=round(confidence, 4),
            matchedKeyword=None,
        )

    def retrain(self, request: RetrainRequest) -> dict:
        new_records = [
            {"text": item.description, "category": item.category, "type": item.type}
            for item in request.examples
        ]
        self.classifier.retrain(new_records)
        return {
            "status": "OK",
            "message": f"Model retrained successfully with {len(new_records)} new samples",
            "total_samples": len(new_records),
        }
