package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.request.BudgetRequest;
import smartfinance.dto.response.BudgetResponse;
import smartfinance.service.BudgetService;

import java.util.List;

@RestController
@RequestMapping("/api/budgets")
@RequiredArgsConstructor
public class BudgetController {

    private final BudgetService budgetService;

    @PostMapping
    public BudgetResponse createBudget(
            Authentication authentication,
            @Valid @RequestBody BudgetRequest request
    ) {
        return budgetService.createBudget(authentication.getName(), request);
    }

    @GetMapping
    public List<BudgetResponse> getBudgets(
            Authentication authentication,
            @RequestParam Integer year,
            @RequestParam Integer month
    ) {
        return budgetService.getBudgets(authentication.getName(), year, month);
    }

    @GetMapping("/{id}")
    public BudgetResponse getBudgetById(
            Authentication authentication,
            @PathVariable Long id
    ) {
        return budgetService.getBudgetById(authentication.getName(), id);
    }

    @PutMapping("/{id}")
    public BudgetResponse updateBudget(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody BudgetRequest request
    ) {
        return budgetService.updateBudget(authentication.getName(), id, request);
    }

    @DeleteMapping("/{id}")
    public void deleteBudget(
            Authentication authentication,
            @PathVariable Long id
    ) {
        budgetService.deleteBudget(authentication.getName(), id);
    }
}