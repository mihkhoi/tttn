package smartfinance.service;

import smartfinance.dto.request.BudgetRequest;
import smartfinance.dto.response.BudgetResponse;

import java.util.List;

public interface BudgetService {

    BudgetResponse createBudget(String email, BudgetRequest request);

    List<BudgetResponse> getBudgets(String email, Integer year, Integer month);

    BudgetResponse getBudgetById(String email, Long id);

    BudgetResponse updateBudget(String email, Long id, BudgetRequest request);

    void deleteBudget(String email, Long id);
}