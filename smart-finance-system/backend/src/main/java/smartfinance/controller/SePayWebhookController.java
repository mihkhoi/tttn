package smartfinance.controller;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import smartfinance.service.SePayService;

import java.util.Map;

@RestController
@RequestMapping("/api/webhooks/sepay")
@RequiredArgsConstructor
@Slf4j
public class SePayWebhookController {

    private final SePayService sePayService;

    @PostMapping
    public ResponseEntity<Map<String, Object>> handleWebhook(@RequestBody String rawBody) {
        try {
            log.info("Received SePay webhook: {}", rawBody);

            String result = sePayService.processWebhook(rawBody);

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", result
            ));
        } catch (Exception e) {
            log.error("Error processing SePay webhook", e);
            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Đã nhận webhook: " + e.getMessage()
            ));
        }
    }
}
