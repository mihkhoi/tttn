package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.request.RecurringTransactionRequest;
import smartfinance.dto.response.RecurringTransactionResponse;
import smartfinance.service.impl.RecurringTransactionServiceImpl;

import java.util.List;

@RestController
@RequestMapping("/api/recurring-transactions")
@RequiredArgsConstructor
public class RecurringTransactionController {

    private final RecurringTransactionServiceImpl recurringTransactionService;

    @PostMapping
    public RecurringTransactionResponse create(
            Authentication authentication,
            @Valid @RequestBody RecurringTransactionRequest request
    ) {
        return recurringTransactionService.create(authentication.getName(), request);
    }

    @GetMapping
    public List<RecurringTransactionResponse> getAll(Authentication authentication) {
        return recurringTransactionService.getAll(authentication.getName());
    }

    @GetMapping("/{id}")
    public RecurringTransactionResponse getById(
            Authentication authentication,
            @PathVariable Long id
    ) {
        return recurringTransactionService.getById(authentication.getName(), id);
    }

    @PutMapping("/{id}")
    public RecurringTransactionResponse update(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody RecurringTransactionRequest request
    ) {
        return recurringTransactionService.update(authentication.getName(), id, request);
    }

    @PatchMapping("/{id}/toggle")
    public RecurringTransactionResponse toggleActive(
            Authentication authentication,
            @PathVariable Long id
    ) {
        return recurringTransactionService.toggleActive(authentication.getName(), id);
    }

    @DeleteMapping("/{id}")
    public void delete(
            Authentication authentication,
            @PathVariable Long id
    ) {
        recurringTransactionService.delete(authentication.getName(), id);
    }

    @PostMapping("/process-now")
    public java.util.Map<String, Object> processNow() {
        int count = recurringTransactionService.processDueNow();
        return java.util.Map.of("processed", count, "message", "Đã xử lý " + count + " giao dịch định kỳ");
    }
}
