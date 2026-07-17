from app.schemas.budget_schema import (
    BudgetRecommendationRequest,
    BudgetRecommendation,
    BudgetRecommendationResponse,
)


class BudgetService:
    def recommend(self, request: BudgetRecommendationRequest) -> BudgetRecommendationResponse:
        recommendations = []
        total_income = request.totalIncome or 0
        total_expense = request.totalExpense or 0

        income_for_budget = total_income * 0.7
        remaining_budget = income_for_budget

        # Ưu tiên các danh mục thiết yếu trước
        priority_map = {
            "Nhà ở": 0.30, "Ăn uống": 0.20, "Đi lại": 0.10,
            "Sức khỏe": 0.10, "Học tập": 0.08, "Giải trí": 0.05,
            "Mua sắm": 0.07,
        }

        sorted_categories = sorted(
            request.categories,
            key=lambda c: (
                list(priority_map.keys()).index(c.categoryName)
                if c.categoryName in priority_map
                else len(priority_map)
            ),
        )

        budget_used = 0
        for cat in sorted_categories:
            cat_name = cat.categoryName or ""
            avg = cat.averageSpending or 0
            max_sp = cat.maxSpending or 0
            curr = cat.currentAmount or 0

            if cat_name in priority_map:
                suggested = income_for_budget * priority_map[cat_name]
            else:
                suggested = avg * 0.85 if avg > 0 else income_for_budget * 0.05

            # Không đề xuất dưới 80% chi tiêu trung bình
            suggested = max(suggested, avg * 0.8) if avg > 0 else suggested
            # Không đề xuất quá 120% chi tiêu tối đa
            suggested = min(suggested, max_sp * 1.2) if max_sp > 0 else suggested
            # Giới hạn không quá 50% ngân sách còn lại
            suggested = min(suggested, remaining_budget * 0.5)
            suggested = round(max(suggested, 0), -3)
            remaining_budget = max(0, remaining_budget - suggested)

            # Tính % đã dùng
            usage_pct = (curr / suggested * 100) if suggested > 0 else 0

            # Lý do chi tiết
            if curr > suggested:
                reason = (
                    f"Bạn đã chi {curr:,.0f}₫, vượt {usage_pct - 100:.0f}% so với "
                    f"ngân sách đề xuất {suggested:,.0f}₫. Cần giảm {curr - suggested:,.0f}₫."
                )
            elif avg > 0:
                reason = (
                    f"Phù hợp với mức chi tiêu trung bình {avg:,.0f}₫. "
                    f"Bạn đã dùng {usage_pct:.0f}% ngân sách."
                )
            else:
                reason = (
                    f"Đề xuất {suggested:,.0f}₫ cho {cat_name} ({priority_map.get(cat_name, 0.05)*100:.0f}% thu nhập)."
                )

            if suggested > 0:
                budget_used += suggested
                recommendations.append(BudgetRecommendation(
                    categoryName=cat_name,
                    suggestedLimit=suggested,
                    reason=reason,
                ))

        # Thêm gợi ý tổng quan
        if not recommendations:
            recommendations.append(BudgetRecommendation(
                categoryName="Chi tiêu chung",
                suggestedLimit=income_for_budget,
                reason=(
                    f"Gợi ý dành 70% thu nhập ({income_for_budget:,.0f}₫) cho chi tiêu "
                    f"và 30% ({total_income * 0.3:,.0f}₫) cho tiết kiệm & đầu tư."
                ),
            ))

        # Nếu chưa dùng hết ngân sách, thêm gợi ý tiết kiệm
        savings_suggested = total_income * 0.3
        if savings_suggested > 0:
            recommendations.append(BudgetRecommendation(
                categoryName="Tiết kiệm",
                suggestedLimit=savings_suggested,
                reason=(
                    f"Mục tiêu tiết kiệm: {savings_suggested:,.0f}₫ (30% thu nhập). "
                    f"Đã phân bổ {budget_used:,.0f}₫ cho chi tiêu, "
                    f"còn {remaining_budget:,.0f}₫ có thể bổ sung vào tiết kiệm."
                ),
            ))

        return BudgetRecommendationResponse(recommendations=recommendations)
