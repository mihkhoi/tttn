package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.request.BankConnectionRequest;
import smartfinance.dto.response.BankConnectionResponse;
import smartfinance.service.BankConnectionService;

import java.util.List;

@RestController
@RequestMapping("/api/bank-connections")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class BankConnectionController {

    private final BankConnectionService bankConnectionService;

    @PostMapping
    public BankConnectionResponse create(Authentication authentication, @Valid @RequestBody BankConnectionRequest request) {
        return bankConnectionService.create(authentication.getName(), request);
    }

    @GetMapping
    public List<BankConnectionResponse> getAll(Authentication authentication) {
        return bankConnectionService.getAll(authentication.getName());
    }

    @GetMapping("/{id}")
    public BankConnectionResponse getById(Authentication authentication, @PathVariable Long id) {
        return bankConnectionService.getById(authentication.getName(), id);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<String> delete(Authentication authentication, @PathVariable Long id) {
        bankConnectionService.delete(authentication.getName(), id);
        return ResponseEntity.ok("Đã xóa kết nối ngân hàng");
    }

    @PostMapping("/{id}/sync")
    public ResponseEntity<String> sync(Authentication authentication, @PathVariable Long id) {
        String result = bankConnectionService.sync(authentication.getName(), id);
        return ResponseEntity.ok(result);
    }
}
