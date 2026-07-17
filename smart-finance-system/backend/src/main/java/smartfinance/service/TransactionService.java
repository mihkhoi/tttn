package smartfinance.service;

import smartfinance.dto.request.TransactionRequest;
import smartfinance.dto.response.PagedResponse;
import smartfinance.dto.response.TransactionResponse;

import java.util.List;

public interface TransactionService {

    TransactionResponse createTransaction(String email, TransactionRequest request);

    List<TransactionResponse> getTransactions(String email);

    PagedResponse<TransactionResponse> getTransactionsPaged(String email, int page, int size);

    TransactionResponse getTransactionById(String email, Long id);

    TransactionResponse updateTransaction(String email, Long id, TransactionRequest request);

    void deleteTransaction(String email, Long id);

    void deleteTransactions(String email, List<Long> ids);
}