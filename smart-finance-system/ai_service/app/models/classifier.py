import os
import json
import joblib
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.ensemble import RandomForestClassifier
from sklearn.pipeline import Pipeline

MODEL_DIR = os.path.join(os.path.dirname(__file__), "..", "..", "models")
MODEL_PATH = os.path.join(MODEL_DIR, "classifier.joblib")
TRAINING_DATA_PATH = os.path.join(MODEL_DIR, "training_data.json")

SEED_DATA = [
    # === LƯƠNG (INCOME) ===
    {"text": "lương tháng 6", "category": "Lương", "type": "INCOME"},
    {"text": "nhận lương tháng 7", "category": "Lương", "type": "INCOME"},
    {"text": "tiền lương tháng 5", "category": "Lương", "type": "INCOME"},
    {"text": "salary tháng 6", "category": "Lương", "type": "INCOME"},
    {"text": "tiền công làm thêm", "category": "Lương", "type": "INCOME"},
    {"text": "thưởng tháng 6", "category": "Lương", "type": "INCOME"},
    {"text": "bonus cuối năm", "category": "Lương", "type": "INCOME"},
    {"text": "thu nhập freelance", "category": "Lương", "type": "INCOME"},
    {"text": "freelance payment", "category": "Lương", "type": "INCOME"},
    {"text": "tiền thưởng dự án", "category": "Lương", "type": "INCOME"},
    {"text": "thu nhập từ bán hàng", "category": "Lương", "type": "INCOME"},
    {"text": "lương tháng 8", "category": "Lương", "type": "INCOME"},
    {"text": "lương tháng 9", "category": "Lương", "type": "INCOME"},
    {"text": "thanh toán hợp đồng", "category": "Lương", "type": "INCOME"},
    {"text": "thu nhập từ đầu tư", "category": "Lương", "type": "INCOME"},
    {"text": "cổ tức", "category": "Lương", "type": "INCOME"},
    {"text": "lãi ngân hàng", "category": "Lương", "type": "INCOME"},
    {"text": "tiền hoa hồng", "category": "Lương", "type": "INCOME"},
    {"text": "commission", "category": "Lương", "type": "INCOME"},
    {"text": "thu nhập thụ động", "category": "Lương", "type": "INCOME"},
    {"text": "tiền tip", "category": "Lương", "type": "INCOME"},
    {"text": "thu nhập từ youtube", "category": "Lương", "type": "INCOME"},
    {"text": "bán hàng online", "category": "Lương", "type": "INCOME"},
    # === ĂN UỐNG (EXPENSE) ===
    {"text": "ăn sáng bánh mì", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "ăn trưa cơm văn phòng", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "ăn tối với bạn", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "phở bò sáng nay", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "cơm tấm bình dân", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "trà sữa", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "cafe", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "cà phê sáng", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "nước uống", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "bún bò", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "mì quảng", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "đồ ăn vặt", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "restaurant", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "food", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "mua thức ăn ở siêu thị", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "bún chả", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "bánh cuốn", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "bánh mì pate", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "cơm gà", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "lẩu", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "sushi", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "pizza", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "mì gói", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "chè", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "kem", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "trái cây", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "ăn vặt linh tinh", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "ăn sáng", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "ăn trưa", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "ăn tối", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "đi ăn cùng đồng nghiệp", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "đặt đồ ăn grab food", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "grab food", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "now", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "shopeefood", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "ăn nhậu với bạn", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "bida", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "tiệc sinh nhật", "category": "Ăn uống", "type": "EXPENSE"},
    {"text": "liên hoan công ty", "category": "Ăn uống", "type": "EXPENSE"},
    # === ĐI LẠI (EXPENSE) ===
    {"text": "đổ xăng xe", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "xăng xe máy", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "đi grab đi làm", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "grab", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "taxi", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "xe buýt", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "bus", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "gửi xe", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "vé xe tháng", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "bảo dưỡng xe", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "sửa xe", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "đổ xăng", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "rửa xe", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "thay nhớt", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "mua bảo hiểm xe", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "đăng kiểm xe", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "tàu điện", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "vé máy bay", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "tàu hỏa", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "phí cầu đường", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "đỗ xe", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "thuê xe máy", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "thuê ô tô", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "xe ôm", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "điện thoại gọi grab", "category": "Đi lại", "type": "EXPENSE"},
    {"text": "be", "category": "Đi lại", "type": "EXPENSE"},
    # === MUA SẮM (EXPENSE) ===
    {"text": "mua áo mới", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "shopee đặt hàng", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "lazada mua đồ", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "tiki", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua quần áo", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "giày dép", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "shopping", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "đi siêu thị mua đồ", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua đồ dùng gia đình", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mỹ phẩm", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "đi chợ", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua sắm online", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua đồ điện tử", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua điện thoại", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua laptop", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua quà", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "phụ kiện", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "trang sức", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "đồng hồ", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "túi xách", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua sách", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua đồ dùng cá nhân", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua giày", "category": "Mua sắm", "type": "EXPENSE"},
    {"text": "mua nội thất", "category": "Mua sắm", "type": "EXPENSE"},
    # === NHÀ Ở (EXPENSE) ===
    {"text": "tiền trọ tháng 6", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "thuê nhà", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "điện tháng này", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "tiền điện", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "tiền nước", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "internet", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "wifi", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "rent", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "phí chung cư", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "sửa nhà", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "tiền thuê nhà", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "đóng tiền điện", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "đóng tiền nước", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "cước internet", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "truyền hình cáp", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "phí vệ sinh", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "mua đồ nội thất", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "sơn nhà", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "sửa ống nước", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "thợ điện", "category": "Nhà ở", "type": "EXPENSE"},
    # === HỌC TẬP (EXPENSE) ===
    {"text": "mua sách học", "category": "Học tập", "type": "EXPENSE"},
    {"text": "khóa học online", "category": "Học tập", "type": "EXPENSE"},
    {"text": "học phí", "category": "Học tập", "type": "EXPENSE"},
    {"text": "tài liệu học tập", "category": "Học tập", "type": "EXPENSE"},
    {"text": "bút vở", "category": "Học tập", "type": "EXPENSE"},
    {"text": "course tiếng anh", "category": "Học tập", "type": "EXPENSE"},
    {"text": "học thêm", "category": "Học tập", "type": "EXPENSE"},
    {"text": "lệ phí thi", "category": "Học tập", "type": "EXPENSE"},
    {"text": "đóng học phí", "category": "Học tập", "type": "EXPENSE"},
    {"text": "mua sách giáo khoa", "category": "Học tập", "type": "EXPENSE"},
    {"text": "học lái xe", "category": "Học tập", "type": "EXPENSE"},
    {"text": "khóa học lập trình", "category": "Học tập", "type": "EXPENSE"},
    {"text": "học tiếng nhật", "category": "Học tập", "type": "EXPENSE"},
    {"text": "học tiếng trung", "category": "Học tập", "type": "EXPENSE"},
    {"text": "mua giáo trình", "category": "Học tập", "type": "EXPENSE"},
    {"text": "đăng ký khóa học", "category": "Học tập", "type": "EXPENSE"},
    # === GIẢI TRÍ (EXPENSE) ===
    {"text": "xem phim", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "netflix", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "game", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "du lịch", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "karaoke", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "vé xem phim", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "cinema", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "concert", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "đi chơi cuối tuần", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "thể thao", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "xem bóng đá", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "vé concert", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "spotify", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "youtube premium", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "đi bơi", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "tập gym", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "câu lạc bộ", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "xem ca nhạc", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "chơi bowling", "category": "Giải trí", "type": "EXPENSE"},
    {"text": "trượt băng", "category": "Giải trí", "type": "EXPENSE"},
    # === SỨC KHỎE (EXPENSE) ===
    {"text": "khám bệnh", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "mua thuốc", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "bệnh viện", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "khám sức khỏe", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "mua thuốc cảm", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "đi khám răng", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "khám mắt", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "tập gym", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "yoga", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "vitamin", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "bảo hiểm y tế", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "khám da liễu", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "nha khoa", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "xét nghiệm máu", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "vật lý trị liệu", "category": "Sức khỏe", "type": "EXPENSE"},
    {"text": "mua kính thuốc", "category": "Sức khỏe", "type": "EXPENSE"},
    # === HÓA ĐƠN / DỊCH VỤ ===
    {"text": "điện thoại trả góp", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "cước di động", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "nạp tiền điện thoại", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "hóa đơn điện", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "hóa đơn nước", "category": "Nhà ở", "type": "EXPENSE"},
    {"text": "hóa đơn internet", "category": "Nhà ở", "type": "EXPENSE"},
]


class TransactionClassifier:
    def __init__(self):
        self.pipeline = None
        self.category_labels = []
        self.type_labels = []

    def _prepare_data(self, records):
        texts, categories, types = [], [], []
        for r in records:
            texts.append(r["text"])
            categories.append(r["category"])
            types.append(r["type"])
        return texts, categories, types

    def train(self, records=None):
        if records is None:
            records = SEED_DATA
        texts, categories, types = self._prepare_data(records)
        self.category_labels = sorted(set(categories))
        self.type_labels = sorted(set(types))

        pipeline = Pipeline([
            ("tfidf", TfidfVectorizer(
                max_features=3000,
                ngram_range=(1, 3),
                sublinear_tf=True,
                analyzer="char_wb",
            )),
            ("clf", RandomForestClassifier(
                n_estimators=300,
                max_depth=20,
                random_state=42,
                class_weight="balanced",
                min_samples_leaf=1,
            )),
        ])
        pipeline.fit(texts, categories)
        self.pipeline = pipeline

        os.makedirs(MODEL_DIR, exist_ok=True)
        joblib.dump(self, MODEL_PATH)

    def predict(self, text):
        if self.pipeline is None:
            if os.path.exists(MODEL_PATH):
                loaded = joblib.load(MODEL_PATH)
                self.pipeline = loaded.pipeline
                self.category_labels = loaded.category_labels
                self.type_labels = loaded.type_labels
            else:
                self.train()

        predicted_category = self.pipeline.predict([text])[0]
        probas = self.pipeline.predict_proba([text])[0]
        confidence = float(max(probas))

        type_lookup = {"Lương": "INCOME"}
        predicted_type = type_lookup.get(predicted_category, "EXPENSE")

        return {
            "predictedCategory": predicted_category,
            "predictedType": predicted_type,
            "confidence": round(confidence, 4),
        }

    def predict_top3(self, text):
        if self.pipeline is None:
            self.predict(text)

        probas = self.pipeline.predict_proba([text])[0]
        classes = self.pipeline.classes_
        top3_idx = np.argsort(probas)[-3:][::-1]
        return [
            {"category": classes[i], "confidence": round(float(probas[i]), 4)}
            for i in top3_idx
        ]

    def retrain(self, new_records):
        all_records = list(SEED_DATA)
        if os.path.exists(TRAINING_DATA_PATH):
            with open(TRAINING_DATA_PATH, "r", encoding="utf-8") as f:
                try:
                    existing = json.load(f)
                    all_records.extend(existing)
                except (json.JSONDecodeError, Exception):
                    pass
        all_records.extend(new_records)
        with open(TRAINING_DATA_PATH, "w", encoding="utf-8") as f:
            json.dump(all_records, f, ensure_ascii=False, indent=2)
        self.train(all_records)

    @staticmethod
    def load():
        if os.path.exists(MODEL_PATH):
            return joblib.load(MODEL_PATH)
        classifier = TransactionClassifier()
        classifier.train()
        return classifier
