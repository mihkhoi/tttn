package smartfinance.service;

import smartfinance.dto.response.SePayConfigResponse;

import java.util.List;
import java.util.Map;

public interface SePayService {
    SePayConfigResponse saveConfig(String email, String apiToken, String bankAccountNumber, String bankName);
    SePayConfigResponse getConfig(String email);
    void deleteConfig(String email);
    List<Map<String, Object>> fetchTransactions(String email, int limit);
    String syncTransactions(String email);
    String processWebhook(String rawBody);
}
