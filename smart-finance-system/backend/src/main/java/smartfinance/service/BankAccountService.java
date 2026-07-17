package smartfinance.service;

import smartfinance.dto.request.BankAccountRequest;
import smartfinance.dto.response.BankAccountResponse;

import java.util.List;

public interface BankAccountService {

    BankAccountResponse create(String email, BankAccountRequest request);

    List<BankAccountResponse> getAll(String email);

    BankAccountResponse getById(String email, Long id);

    BankAccountResponse update(String email, Long id, BankAccountRequest request);

    void delete(String email, Long id);
}
