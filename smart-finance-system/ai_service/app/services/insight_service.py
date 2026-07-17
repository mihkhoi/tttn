import os
import json
import logging
import urllib.request
import urllib.error
from typing import List

from app.schemas.insight_schema import (
    SpendingInsightRequest,
    SpendingInsight,
    SpendingInsightResponse,
)


class InsightService:
    def __init__(self):
        self.api_key = os.environ.get("OPENROUTER_API_KEY")

    def _call_llm(self, prompt: str) -> str | None:
        if not self.api_key:
            return None
        try:
            data = json.dumps({
                "model": "openai/gpt-3.5-turbo",
                "messages": [{"role": "user", "content": prompt}],
                "max_tokens": 200,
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

    def analyze(self, request: SpendingInsightRequest) -> SpendingInsightResponse:
        insights: List[SpendingInsight] = []

        total_expense = request.totalExpense or 0
        prev_expense = request.previousTotalExpense or 0
        income = request.totalIncome or 0
        savings_rate = ((income - total_expense) / income * 100) if income > 0 else 0

        if total_expense > income > 0:
            insights.append(SpendingInsight(
                type="overspend",
                title="Chi tiêu vượt thu nhập",
                description=(
                    f"Ban dang chi {total_expense:,.0f}₫ nhung chi thu {income:,.0f}₫. "
                    "Ban dang chi nhieu hon thu nhap, hay xem xet cat giam "
                    "cac khoan chi khong can thiet ngay lap tuc."
                ),
                severity="high",
            ))

        if prev_expense > 0:
            diff_pct = ((total_expense - prev_expense) / prev_expense) * 100
            if diff_pct > 30:
                insights.append(SpendingInsight(
                    type="spike",
                    title=f"Chi tieu tang manh {diff_pct:.0f}%",
                    description=(
                        f"Chi tieu thang nay tang {diff_pct:.0f}% so voi thang truoc "
                        f"({total_expense:,.0f}₫ vs {prev_expense:,.0f}₫). "
                        "Hay xem lai cac khoan chi bat thuong de kiem soat."
                    ),
                    severity="medium",
                ))
            elif diff_pct < -20:
                insights.append(SpendingInsight(
                    type="good",
                    title=f"Chi tieu giam tot {abs(diff_pct):.0f}%",
                    description=(
                        f"Chi tieu thang nay giam {abs(diff_pct):.0f}% so voi thang truoc. "
                        "Rat tot! Hay duy tri thoi quen chi tieu hop ly nay."
                    ),
                    severity="low",
                ))
            elif abs(diff_pct) <= 10:
                insights.append(SpendingInsight(
                    type="stable",
                    title="Chi tieu on dinh",
                    description=(
                        f"Chi tieu thang nay gan nhu khong doi so voi thang truoc "
                        f"({diff_pct:+.1f}%). Ban dang kiem soat chi tieu rat tot."
                    ),
                    severity="low",
                ))

        if income > 0 and total_expense > 0:
            if savings_rate >= 30:
                insights.append(SpendingInsight(
                    type="savings_good",
                    title=f"Ty le tiet kiem tot {savings_rate:.0f}%",
                    description=(
                        f"Ban tiet kiem duoc {savings_rate:.0f}% thu nhap "
                        f"({income - total_expense:,.0f}₫). Day la ty le rat tot, "
                        "hay tiep tuc duy tri!"
                    ),
                    severity="low",
                ))
            elif 10 <= savings_rate < 30:
                insights.append(SpendingInsight(
                    type="savings_ok",
                    title=f"Ty le tiet kiem {savings_rate:.0f}%",
                    description=(
                        f"Ban tiet kiem duoc {savings_rate:.0f}% thu nhap. "
                        "Hay co gang dat muc tieu 30% de co tai chinh vung vang hon."
                    ),
                    severity="low",
                ))
            elif savings_rate < 0:
                insights.append(SpendingInsight(
                    type="savings_bad",
                    title="Dang chi tieu vuot thu nhap",
                    description=(
                        f"Ban dang tieu nhieu hon thu nhap {abs(savings_rate):.0f}%. "
                        "Can cat giam chi tieu ngay de tranh no nan."
                    ),
                    severity="high",
                ))

        for cat in request.categories:
            cat_name = cat.categoryName or ""
            curr = cat.currentAmount or 0
            prev = cat.previousAmount or 0
            avg = cat.averageSpending or 0

            if prev == 0 and curr > 500000:
                insights.append(SpendingInsight(
                    type="category_new",
                    title=f"{cat_name} phat sinh moi {curr:,.0f}₫",
                    description=(
                        f"Ban moi chi {curr:,.0f}₫ cho '{cat_name}' thang nay, "
                        "trong khi thang truoc khong co khoan chi nao. "
                        "Hay can nhac co thuc su can thiet khong."
                    ),
                    severity="medium",
                ))
            elif prev > 0:
                cat_diff = ((curr - prev) / prev) * 100
                threshold = max(50, 30 * (500000 / max(curr, 1)))
                if cat_diff > threshold and curr > 200000:
                    insights.append(SpendingInsight(
                        type="category_spike",
                        title=f"{cat_name} tang dot bien {cat_diff:.0f}%",
                        description=(
                            f"Chi tieu '{cat_name}' tang {cat_diff:.0f}% so voi thang truoc "
                            f"(tu {prev:,.0f}₫ len {curr:,.0f}₫). "
                            "Hay xem xet co thuc su can thiet khong."
                        ),
                        severity="medium",
                    ))

            if avg > 0 and curr > avg * 2.0:
                insights.append(SpendingInsight(
                    type="over_avg",
                    title=f"{cat_name} cao hon trung binh",
                    description=(
                        f"{cat_name} thang nay ({curr:,.0f}₫) cao hon "
                        f"{((curr / avg) - 1) * 100:.0f}% so voi muc trung binh "
                        f"({avg:,.0f}₫)."
                    ),
                    severity="medium",
                ))

        if self.api_key and income > 0:
            cat_summary = "\n".join(
                f"- {c.categoryName}: {c.currentAmount:,.0f}₫ "
                f"(TB: {c.averageSpending:,.0f}₫, Truoc: {c.previousAmount:,.0f}₫)"
                for c in request.categories
            )
            prompt = (
                f"Dua tren du lieu tai chinh sau, dua ra 1-2 goi y ngan gon "
                f"giup cai thien tinh hinh tai chinh (tra loi tieng Viet, toi da 3 dong):\n"
                f"Thu nhap: {income:,.0f}₫\n"
                f"Chi tieu: {total_expense:,.0f}₫\n"
                f"Tiet kiem: {savings_rate:.0f}%\n"
                f"Cac danh muc:\n{cat_summary}"
            )
            llm_advice = self._call_llm(prompt)
            if llm_advice:
                insights.append(SpendingInsight(
                    type="ai_advice",
                    title="Goi y tu AI",
                    description=llm_advice[:300],
                    severity="low",
                ))

        if not insights:
            if total_expense == 0 and income == 0:
                insights.append(SpendingInsight(
                    type="no_data",
                    title="Chua co du lieu",
                    description="Thang nay chua co giao dich nao. Hay bat dau ghi chep thu chi cua ban!",
                    severity="low",
                ))
            else:
                insights.append(SpendingInsight(
                    type="normal",
                    title="Chi tieu binh thuong",
                    description=(
                        "Chi tieu thang nay on dinh, khong co bien dong bat thuong."
                    ),
                    severity="low",
                ))

        return SpendingInsightResponse(insights=insights)
