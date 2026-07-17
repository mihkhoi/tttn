import math
from typing import List


class PredictionService:
    def predict(self, monthly_amounts: List[float], months_ahead: int) -> dict:
        n = len(monthly_amounts)

        if n == 0:
            return {
                "predicted_amounts": [0] * months_ahead,
                "labels": [f"Tháng {i+1}" for i in range(months_ahead)],
                "trend": "unknown",
                "confidence": 0,
            }

        if n == 1:
            val = monthly_amounts[0]
            return {
                "predicted_amounts": [val] * months_ahead,
                "labels": [f"Tháng {i+1}" for i in range(months_ahead)],
                "trend": "flat",
                "confidence": 0.3,
            }

        # Linear regression
        x_vals = list(range(n))
        y_vals = monthly_amounts
        sum_x = sum(x_vals)
        sum_y = sum(y_vals)
        sum_xy = sum(x * y for x, y in zip(x_vals, y_vals))
        sum_xx = sum(x * x for x in x_vals)
        denom = n * sum_xx - sum_x * sum_x

        if denom == 0:
            b = 0
        else:
            b = (n * sum_xy - sum_x * sum_y) / denom
        a = (sum_y - b * sum_x) / n

        # Calculate R-squared for confidence
        y_mean = sum_y / n
        ss_res = sum((y - (a + b * x)) ** 2 for x, y in zip(x_vals, y_vals))
        ss_tot = sum((y - y_mean) ** 2 for y in y_vals)
        r_squared = 1 - (ss_res / ss_tot) if ss_tot > 0 else 0
        confidence = round(max(0, min(0.95, r_squared * 0.8 + 0.2)), 2)

        # Determine trend
        if b > 0:
            trend = "up"
        elif b < 0:
            trend = "down"
        else:
            trend = "flat"

        predicted = []
        labels = []
        for i in range(1, months_ahead + 1):
            next_x = n + i - 1
            val = a + b * next_x
            val = max(0, round(val, 0))
            predicted.append(val)
            labels.append(f"Tháng {i}")

        return {
            "predicted_amounts": predicted,
            "labels": labels,
            "trend": trend,
            "confidence": confidence,
            "avg_monthly": round(y_mean, 0),
            "trend_description": self._trend_description(trend, b, y_mean),
        }

    def _trend_description(self, trend: str, slope: float, avg: float) -> str:
        if trend == "up":
            return (
                f"Chi tiêu có xu hướng tăng {slope:,.0f}₫ mỗi tháng. "
                f"Cần theo dõi và kiểm soát để tránh vượt ngân sách."
            )
        elif trend == "down":
            return (
                f"Chi tiêu có xu hướng giảm {abs(slope):,.0f}₫ mỗi tháng. "
                "Duy trì xu hướng tốt này!"
            )
        else:
            return (
                f"Chi tiêu ổn định ở mức {avg:,.0f}₫ mỗi tháng. "
                "Không có biến động lớn."
            )
