package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.request.SePayConfigRequest;
import smartfinance.dto.response.SePayConfigResponse;
import smartfinance.service.SePayService;

@RestController
@RequestMapping("/api/sepay")
@RequiredArgsConstructor
public class SePayConfigController {

    private final SePayService sePayService;

    @PostMapping("/config")
    public SePayConfigResponse saveConfig(
            Authentication authentication,
            @Valid @RequestBody SePayConfigRequest request) {
        return sePayService.saveConfig(
                authentication.getName(),
                request.getApiToken(),
                request.getBankAccountNumber(),
                request.getBankName());
    }

    @GetMapping("/config")
    public ResponseEntity<SePayConfigResponse> getConfig(Authentication authentication) {
        SePayConfigResponse config = sePayService.getConfig(authentication.getName());
        if (config == null) {
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.ok(config);
    }

    @DeleteMapping("/config")
    public ResponseEntity<String> deleteConfig(Authentication authentication) {
        sePayService.deleteConfig(authentication.getName());
        return ResponseEntity.ok("Đã xóa cấu hình SePay");
    }

    @PostMapping("/sync")
    public ResponseEntity<String> sync(Authentication authentication) {
        String result = sePayService.syncTransactions(authentication.getName());
        return ResponseEntity.ok(result);
    }
}
