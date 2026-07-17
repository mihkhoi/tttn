package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.request.BulkDeleteRequest;
import smartfinance.dto.request.TransactionRequest;
import smartfinance.dto.response.PagedResponse;
import smartfinance.dto.response.TransactionResponse;
import smartfinance.service.TransactionService;

import java.util.List;

@RestController
@RequestMapping("/api/transactions")
@RequiredArgsConstructor
public class TransactionController {

    private final TransactionService transactionService;

    @PostMapping
    public TransactionResponse createTransaction(
            Authentication authentication,
            @Valid @RequestBody TransactionRequest request
    ) {
        return transactionService.createTransaction(authentication.getName(), request);
    }

    @GetMapping
    public List<TransactionResponse> getTransactions(Authentication authentication) {
        return transactionService.getTransactions(authentication.getName());
    }

    @GetMapping("/paged")
    public PagedResponse<TransactionResponse> getTransactionsPaged(
            Authentication authentication,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        return transactionService.getTransactionsPaged(authentication.getName(), page, size);
    }

    @GetMapping("/{id}")
    public TransactionResponse getTransactionById(
            Authentication authentication,
            @PathVariable Long id
    ) {
        return transactionService.getTransactionById(authentication.getName(), id);
    }

    @PutMapping("/{id}")
    public TransactionResponse updateTransaction(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody TransactionRequest request
    ) {
        return transactionService.updateTransaction(authentication.getName(), id, request);
    }

    @DeleteMapping("/{id}")
    public void deleteTransaction(
            Authentication authentication,
            @PathVariable Long id
    ) {
        transactionService.deleteTransaction(authentication.getName(), id);
    }

    @DeleteMapping("/bulk")
    public void deleteTransactions(
            Authentication authentication,
            @Valid @RequestBody BulkDeleteRequest request
    ) {
        transactionService.deleteTransactions(authentication.getName(), request.getIds());
    }
}
