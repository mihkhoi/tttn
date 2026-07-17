import re
import os
import json
import logging
import urllib.request
import urllib.error

class ChatService:
    def __init__(self):
        self.api_key = os.environ.get("OPENROUTER_API_KEY")
        self.use_llm = bool(self.api_key)

    def _call_openrouter(self, message: str, context: str = None) -> str | None:
        if not self.api_key:
            return None

        system_msg = "Ban la tro ly tai chinh thong minh cua ung dung Smart Finance. Tra loi bang tieng Viet, ngan gon, than thien, chinh xac."
        if context:
            system_msg += f"\n\nDu lieu tai chinh nguoi dung:\n{context}"

        data = json.dumps({
            "model": "openai/gpt-3.5-turbo",
            "messages": [
                {"role": "system", "content": system_msg},
                {"role": "user", "content": message},
            ],
            "max_tokens": 500,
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

        try:
            with urllib.request.urlopen(req, timeout=15) as resp:
                result = json.loads(resp.read().decode())
                return result["choices"][0]["message"]["content"].strip()
        except Exception:
            return None

    def chat(self, message: str, context: str = None) -> dict:
        if self.use_llm:
            reply = self._call_openrouter(message, context)
            if reply:
                return {"reply": reply, "confidence": 0.99}

        msg_lower = message.lower().strip()

        rules = [
            {
                "patterns": [
                    r"làm sao để tiết kiệm", r"cách tiết kiệm",
                    r"làm thế nào để tiết kiệm", r"tiết kiệm tiền",
                    r"cách tiết kiệm chi tiêu", r"làm sao để không tiêu nhiều",
                ],
                "reply": (
                    "Để tiết kiệm hiệu quả, bạn có thể:\n"
                    "1. Theo dõi chi tiêu hàng ngày qua ứng dụng Smart Finance\n"
                    "2. Đặt ngân sách cho từng danh mục (Ăn uống, Đi lại, Mua sắm...)\n"
                    "3. Giảm các khoản chi không cần thiết như ăn ngoài, mua sắm online\n"
                    "4. Đặt mục tiêu tiết kiệm hàng tháng và theo dõi tiến độ\n"
                    "5. Sử dụng tính năng Nhiệm vụ tiết kiệm để tạo động lực\n\n"
                    "Mẹo nhỏ: Hãy thử quy tắc 50/30/20 - 50% thu nhập cho nhu cầu thiết yếu, "
                    "30% cho mong muốn, 20% cho tiết kiệm."
                ),
            },
            {
                "patterns": [
                    r"làm sao để quản lý tài chính", r"quản lý chi tiêu",
                    r"quản lý tiền", r"cách quản lý tài chính",
                    r"quản lý tài chính cá nhân",
                ],
                "reply": (
                    "Smart Finance giúp bạn quản lý tài chính bằng các cách sau:\n"
                    "• Ghi chép giao dịch thu chi hàng ngày\n"
                    "• Phân loại chi tiêu theo danh mục\n"
                    "• Xem báo cáo tổng quan Dashboard\n"
                    "• Đặt ngân sách cho từng danh mục\n"
                    "• Theo dõi xu hướng chi tiêu qua biểu đồ\n"
                    "• Nhận gợi ý thông minh từ AI\n\n"
                    "Bắt đầu bằng cách thêm giao dịch đầu tiên của bạn nhé!"
                ),
            },
            {
                "patterns": [
                    r"tôi đã chi bao nhiêu", r"tổng chi tiêu",
                    r"đã tiêu bao nhiêu", r"chi tiêu tháng này",
                    r"tháng này chi", r"tổng tiền đã chi",
                ],
                "reply": (
                    "Bạn có thể xem tổng chi tiêu tháng này trên màn hình Dashboard.\n"
                    "Vào Dashboard → Xem phần Tổng quan tài chính để biết:\n"
                    "• Tổng thu nhập\n• Tổng chi tiêu\n• Số dư còn lại\n• Chi tiết từng danh mục"
                ),
            },
            {
                "patterns": [
                    r"thu nhập tháng này", r"tổng thu nhập",
                    r"kiếm được bao nhiêu", r"thu nhập",
                ],
                "reply": (
                    "Bạn có thể xem tổng thu nhập tháng này trên Dashboard.\n"
                    "Vào mục Dashboard để biết:\n"
                    "• Tổng thu nhập trong tháng\n"
                    "• So sánh với chi tiêu\n"
                    "• Số dư còn lại"
                ),
            },
            {
                "patterns": [r"ngân sách", r"budget", r"hạn mức", r"đặt ngân sách", r"lập ngân sách"],
                "reply": (
                    "Tính năng Ngân sách giúp bạn kiểm soát chi tiêu:\n"
                    "• Đặt hạn mức cho từng danh mục (Ăn uống, Mua sắm...)\n"
                    "• Theo dõi % đã sử dụng so với ngân sách\n"
                    "• Nhận cảnh báo khi sắp vượt ngân sách\n"
                    "Vào mục Ngân sách để thiết lập!"
                ),
            },
            {
                "patterns": [r"nhiệm vụ", r"mission", r"mục tiêu", r"thử thách", r"tiết kiệm mục tiêu"],
                "reply": (
                    "Tính năng Nhiệm vụ tiết kiệm giúp bạn:\n"
                    "• Đặt mục tiêu tiết kiệm cụ thể\n"
                    "• Theo dõi tiến độ hoàn thành\n"
                    "• Tạo động lực với các thử thách\n"
                    "Vào tab Nhiệm vụ để xem và tạo nhiệm vụ mới!"
                ),
            },
            {
                "patterns": [r"báo cáo", r"report", r"thống kê", r"biểu đồ", r"dashboard"],
                "reply": (
                    "Dashboard cung cấp các báo cáo trực quan:\n"
                    "• Tổng quan thu chi trong tháng\n"
                    "• Biểu đồ tròn phân bố chi tiêu\n"
                    "• So sánh với tháng trước (Trend Analysis)\n"
                    "• Cảnh báo ngân sách\n• Giao dịch gần đây\n"
                    "Bạn có thể chọn tháng/năm để xem báo cáo tùy chỉnh."
                ),
            },
            {
                "patterns": [r"phân loại", r"danh mục", r"category", r"phân loại giao dịch"],
                "reply": (
                    "Smart Finance tự động phân loại giao dịch của bạn:\n"
                    "• Nhập mô tả giao dịch (vd: 'ăn sáng bánh mì')\n"
                    "• AI sẽ tự động gợi ý danh mục phù hợp\n"
                    "• Các danh mục hiện có: Ăn uống, Đi lại, Mua sắm, Nhà ở, Học tập, Giải trí, Lương\n"
                    "Bạn cũng có thể tự tạo danh mục mới trong mục Danh mục!"
                ),
            },
            {
                "patterns": [
                    r"xin chào", r"hello", r"hi", r"chào", r"chào bạn",
                    r"chào bạn", r"chào bot", r"có ai không",
                ],
                "reply": (
                    "Chào bạn! Tôi là trợ lý tài chính của Smart Finance.\n"
                    "Tôi có thể giúp bạn:\n"
                    "• Trả lời câu hỏi về quản lý tài chính\n"
                    "• Gợi ý cách tiết kiệm\n"
                    "• Phân tích chi tiêu của bạn\n"
                    "• Hướng dẫn sử dụng các tính năng\n"
                    "Bạn muốn hỏi gì nào?"
                ),
            },
            {
                "patterns": [r"cảm ơn", r"thanks", r"thank", r"cám ơn"],
                "reply": (
                    "Không có gì bạn! Nếu cần thêm sự trợ giúp, cứ hỏi tôi nhé.\n"
                    "Chúc bạn quản lý tài chính hiệu quả với Smart Finance!"
                ),
            },
            {
                "patterns": [
                    r"tính năng", r"có thể làm gì", r"giúp được gì",
                    r"app có những", r"phần mềm", r"ứng dụng có",
                ],
                "reply": (
                    "Smart Finance có các tính năng chính:\n"
                    "• Dashboard - Tổng quan tài chính\n"
                    "• Giao dịch - Ghi chép thu chi\n"
                    "• Danh mục - Phân loại chi tiêu\n"
                    "• Ngân sách - Lập kế hoạch chi tiêu\n"
                    "• Nhiệm vụ - Thử thách tiết kiệm\n"
                    "• AI - Phân loại & gợi ý thông minh\n"
                    "• Xuất báo cáo - CSV & PDF\n"
                    "• Scan hóa đơn - Tự động tạo giao dịch từ ảnh"
                ),
            },
            {
                "patterns": [r"hướng dẫn", r"cách dùng", r"cách sử dụng", r"bắt đầu"],
                "reply": (
                    "Hướng dẫn sử dụng Smart Finance:\n"
                    "1. Đăng ký/Đăng nhập tài khoản\n"
                    "2. Thêm giao dịch đầu tiên: Giao dịch → Thêm mới\n"
                    "3. Phân loại giao dịch vào danh mục phù hợp\n"
                    "4. Xem Dashboard để theo dõi tổng quan\n"
                    "5. Đặt ngân sách để kiểm soát chi tiêu\n"
                    "6. Tạo nhiệm vụ tiết kiệm để đạt mục tiêu\n"
                    "7. Dùng AI Chat nếu cần tư vấn thêm!"
                ),
            },
            {
                "patterns": [
                    r"nợ", r"nợ nần", r"trả nợ", r"nhiều nợ",
                    r"cách trả nợ", r"giảm nợ",
                ],
                "reply": (
                    "Để quản lý nợ hiệu quả, bạn có thể:\n"
                    "1. Liệt kê tất cả các khoản nợ (số tiền, lãi suất, thời hạn)\n"
                    "2. Ưu tiên trả nợ lãi suất cao trước (phương pháp Avalanche)\n"
                    "3. Hoặc trả nợ nhỏ nhất trước để tạo động lực (phương pháp Snowball)\n"
                    "4. Cắt giảm chi tiêu không cần thiết để dành tiền trả nợ\n"
                    "5. Xem xét tái cấu trúc nợ nếu lãi suất quá cao\n"
                    "Bạn có thể dùng tính năng Dashboard để theo dõi tiến độ nhé!"
                ),
            },
            {
                "patterns": [
                    r"đầu tư", r"cách đầu tư", r"đầu tư tiền",
                    r"nên đầu tư", r"kênh đầu tư",
                ],
                "reply": (
                    "Một số kênh đầu tư phổ biến cho người mới bắt đầu:\n"
                    "1. Gửi tiết kiệm ngân hàng (an toàn, lãi thấp)\n"
                    "2. Quỹ mở / ETF (trung bình, phù hợp người mới)\n"
                    "3. Cổ phiếu (lợi nhuận cao, rủi ro cao)\n"
                    "4. Vàng / Bất động sản (phòng vệ lạm phát)\n\n"
                    "Lưu ý: Hãy tìm hiểu kỹ trước khi đầu tư và không đầu tư "
                    "số tiền bạn không thể mất. Bắt đầu với số tiền nhỏ và đa dạng hóa danh mục."
                ),
            },
        ]

        best_match = None
        best_score = 0

        for rule in rules:
            for pattern in rule["patterns"]:
                if re.search(pattern, msg_lower):
                    score = len(pattern)
                    if score > best_score:
                        best_score = score
                        best_match = rule["reply"]

        if best_match is not None:
            return {
                "reply": best_match,
                "confidence": min(0.5 + best_score / 100, 0.95),
            }

        return {
            "reply": (
                "Xin lỗi, tôi chưa hiểu câu hỏi của bạn.\n"
                "Bạn có thể thử hỏi về:\n"
                "• Chi tiêu tháng này của tôi\n"
                "• Cách tiết kiệm tiền\n"
                "• Quản lý chi tiêu\n"
                "• Ngân sách\n"
                "• Đầu tư tài chính\n"
                "• Các tính năng của ứng dụng\n"
                "• Hướng dẫn sử dụng"
            ),
            "confidence": 0.3,
        }
