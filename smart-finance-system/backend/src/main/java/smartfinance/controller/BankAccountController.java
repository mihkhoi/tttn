package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.request.BankAccountRequest;
import smartfinance.dto.response.BankAccountResponse;
import smartfinance.service.BankAccountService;

import java.util.List;

@RestController
@RequestMapping("/api/bank-accounts")
@RequiredArgsConstructor
public class BankAccountController {

    private final BankAccountService bankAccountService;

    @PostMapping
    public BankAccountResponse create(
            Authentication authentication,
            @Valid @RequestBody BankAccountRequest request
    ) {
        return bankAccountService.create(authentication.getName(), request);
    }

    @GetMapping
    public List<BankAccountResponse> getAll(Authentication authentication) {
        return bankAccountService.getAll(authentication.getName());
    }

    @GetMapping("/{id}")
    public BankAccountResponse getById(
            Authentication authentication,
            @PathVariable Long id
    ) {
        return bankAccountService.getById(authentication.getName(), id);
    }

    @PutMapping("/{id}")
    public BankAccountResponse update(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody BankAccountRequest request
    ) {
        return bankAccountService.update(authentication.getName(), id, request);
    }

    @DeleteMapping("/{id}")
    public void delete(
            Authentication authentication,
            @PathVariable Long id
    ) {
        bankAccountService.delete(authentication.getName(), id);
    }
}
