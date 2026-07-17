package smartfinance.service;

import smartfinance.dto.response.CategoryStatisticResponse;
import smartfinance.dto.response.DailySpendingResponse;
import smartfinance.dto.response.DashboardSummaryResponse;
import smartfinance.dto.response.TrendAnalysisResponse;

import java.util.List;

public interface ReportService {
    DashboardSummaryResponse getDashboardSummary(String email, Integer year, Integer month);
    List<CategoryStatisticResponse> getCategoryStatistics(String email, Integer year, Integer month);
    TrendAnalysisResponse getTrendAnalysis(String email, Integer year, Integer month);
    List<DailySpendingResponse> getDailySpending(String email, Integer year, Integer month);
}
