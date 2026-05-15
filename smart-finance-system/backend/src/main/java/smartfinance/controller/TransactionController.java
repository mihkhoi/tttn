package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.request.TransactionRequest;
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
}