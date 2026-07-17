package smartfinance.service;

import smartfinance.dto.request.RecurringTransactionRequest;
import smartfinance.dto.response.RecurringTransactionResponse;

import java.util.List;

public interface RecurringTransactionService {

    RecurringTransactionResponse create(String email, RecurringTransactionRequest request);

    List<RecurringTransactionResponse> getAll(String email);

    RecurringTransactionResponse getById(String email, Long id);

    RecurringTransactionResponse update(String email, Long id, RecurringTransactionRequest request);

    RecurringTransactionResponse toggleActive(String email, Long id);

    void delete(String email, Long id);

    int processDueNow();
}
