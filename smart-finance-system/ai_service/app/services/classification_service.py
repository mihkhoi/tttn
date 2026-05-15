from app.schemas.classification_schema import (
    TransactionClassificationRequest,
    TransactionClassificationResponse,
)


class ClassificationService:
    def __init__(self):
        self.rules = [
            {
                "category": "Ăn uống",
                "type": "EXPENSE",
                "keywords": [
                    "ăn", "cơm", "phở", "bún", "mì", "trà sữa", "cafe",
                    "cà phê", "coffee", "nước", "đồ ăn", "ăn sáng",
                    "ăn trưa", "ăn tối", "restaurant", "food"
                ],
            },
            {
                "category": "Đi lại",
                "type": "EXPENSE",
                "keywords": [
                    "xăng", "grab", "taxi", "bus", "xe buýt", "gửi xe",
                    "vé xe", "đi lại", "transport", "bike", "car"
                ],
            },
            {
                "category": "Mua sắm",
                "type": "EXPENSE",
                "keywords": [
                    "mua", "shopee", "lazada", "tiki", "quần áo", "giày",
                    "shopping", "đồ dùng", "siêu thị", "mart"
                ],
            },
            {
                "category": "Nhà ở",
                "type": "EXPENSE",
                "keywords": [
                    "tiền trọ", "trọ", "thuê nhà", "điện", "nước",
                    "internet", "wifi", "nhà", "rent"
                ],
            },
            {
                "category": "Học tập",
                "type": "EXPENSE",
                "keywords": [
                    "sách", "khóa học", "học phí", "tài liệu", "bút",
                    "vở", "course", "education", "study"
                ],
            },
            {
                "category": "Giải trí",
                "type": "EXPENSE",
                "keywords": [
                    "phim", "netflix", "game", "du lịch", "karaoke",
                    "giải trí", "vé xem phim", "cinema"
                ],
            },
            {
                "category": "Lương",
                "type": "INCOME",
                "keywords": [
                    "lương", "salary", "tiền công", "thưởng", "bonus",
                    "thu nhập", "freelance", "payment"
                ],
            },
        ]

    def classify(
        self,
        request: TransactionClassificationRequest,
    ) -> TransactionClassificationResponse:
        description = request.description.lower().strip()

        best_match = None
        best_keyword = None

        for rule in self.rules:
            for keyword in rule["keywords"]:
                if keyword.lower() in description:
                    best_match = rule
                    best_keyword = keyword
                    break

            if best_match is not None:
                break

        if best_match is None:
            return TransactionClassificationResponse(
                predictedCategory="Khác",
                predictedType="EXPENSE",
                confidence=0.4,
                matchedKeyword=None,
            )

        return TransactionClassificationResponse(
            predictedCategory=best_match["category"],
            predictedType=best_match["type"],
            confidence=0.9,
            matchedKeyword=best_keyword,
        )