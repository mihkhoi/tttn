package smartfinance.service;

import smartfinance.dto.response.CategoryStatisticResponse;
import smartfinance.dto.response.DashboardSummaryResponse;

import java.util.List;

public interface ReportService {

    DashboardSummaryResponse getDashboardSummary(String email, Integer year, Integer month);

    List<CategoryStatisticResponse> getCategoryStatistics(String email, Integer year, Integer month);
}