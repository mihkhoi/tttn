package smartfinance.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;
import smartfinance.dto.request.AiClassificationRequest;
import smartfinance.dto.response.AiClassificationResponse;
import smartfinance.service.AiService;

@RestController
@RequestMapping("/api/ai")
@RequiredArgsConstructor
public class AiController {

    private final AiService aiService;

    @PostMapping("/classify")
    public AiClassificationResponse classifyTransaction(
            @Valid @RequestBody AiClassificationRequest request
    ) {
        return aiService.classifyTransaction(request);
    }
}