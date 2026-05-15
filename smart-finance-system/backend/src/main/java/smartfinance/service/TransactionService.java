package smartfinance.service;

import smartfinance.dto.request.TransactionRequest;
import smartfinance.dto.response.TransactionResponse;

import java.util.List;

public interface TransactionService {

    TransactionResponse createTransaction(String email, TransactionRequest request);

    List<TransactionResponse> getTransactions(String email);

    TransactionResponse getTransactionById(String email, Long id);

    TransactionResponse updateTransaction(String email, Long id, TransactionRequest request);

    void deleteTransaction(String email, Long id);
}