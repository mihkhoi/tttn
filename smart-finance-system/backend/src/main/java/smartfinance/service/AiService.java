package smartfinance.service;

import smartfinance.dto.request.AiClassificationRequest;
import smartfinance.dto.response.AiClassificationResponse;

public interface AiService {

    AiClassificationResponse classifyTransaction(AiClassificationRequest request);
}