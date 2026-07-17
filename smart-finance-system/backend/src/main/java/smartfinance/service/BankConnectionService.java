package smartfinance.service;

import smartfinance.dto.request.BankConnectionRequest;
import smartfinance.dto.response.BankConnectionResponse;

import java.util.List;

public interface BankConnectionService {
    BankConnectionResponse create(String email, BankConnectionRequest request);
    List<BankConnectionResponse> getAll(String email);
    BankConnectionResponse getById(String email, Long id);
    void delete(String email, Long id);
    String sync(String email, Long id);
}
