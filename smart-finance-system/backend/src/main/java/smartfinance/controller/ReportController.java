package smartfinance.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.response.CategoryStatisticResponse;
import smartfinance.dto.response.DashboardSummaryResponse;
import smartfinance.service.ReportService;

import java.util.List;

@RestController
@RequestMapping("/api/reports")
@RequiredArgsConstructor
public class ReportController {

    private final ReportService reportService;

    @GetMapping("/dashboard")
    public DashboardSummaryResponse getDashboardSummary(
            Authentication authentication,
            @RequestParam Integer year,
            @RequestParam Integer month
    ) {
        return reportService.getDashboardSummary(
                authentication.getName(),
                year,
                month
        );
    }

    @GetMapping("/categories")
    public List<CategoryStatisticResponse> getCategoryStatistics(
            Authentication authentication,
            @RequestParam Integer year,
            @RequestParam Integer month
    ) {
        return reportService.getCategoryStatistics(
                authentication.getName(),
                year,
                month
        );
    }
}