package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import smartfinance.dto.request.BankAccountRequest;
import smartfinance.dto.response.BankAccountResponse;
import smartfinance.entity.BankAccount;
import smartfinance.entity.User;
import smartfinance.repository.BankAccountRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.BankAccountService;

import java.util.List;

@Service
@RequiredArgsConstructor
public class BankAccountServiceImpl implements BankAccountService {

    private final BankAccountRepository bankAccountRepository;
    private final UserRepository userRepository;

    @Override
    @Transactional
    public BankAccountResponse create(String email, BankAccountRequest request) {
        User user = getUserByEmail(email);

        if (request.isDefault()) {
            clearDefaultFlag(user.getId());
        }

        BankAccount account = BankAccount.builder()
                .accountName(request.getAccountName())
                .accountNumber(request.getAccountNumber())
                .bankName(request.getBankName())
                .balance(request.getBalance())
                .isDefault(request.isDefault())
                .user(user)
                .build();

        BankAccount saved = bankAccountRepository.save(account);

        return mapToResponse(saved);
    }

    @Override
    public List<BankAccountResponse> getAll(String email) {
        User user = getUserByEmail(email);

        return bankAccountRepository.findByUserIdOrderByIsDefaultDescCreatedAtDesc(user.getId())
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    public BankAccountResponse getById(String email, Long id) {
        User user = getUserByEmail(email);

        BankAccount account = bankAccountRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Bank account not found"));

        return mapToResponse(account);
    }

    @Override
    @Transactional
    public BankAccountResponse update(String email, Long id, BankAccountRequest request) {
        User user = getUserByEmail(email);

        BankAccount account = bankAccountRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Bank account not found"));

        if (request.isDefault() && !account.isDefault()) {
            clearDefaultFlag(user.getId());
        }

        account.setAccountName(request.getAccountName());
        account.setAccountNumber(request.getAccountNumber());
        account.setBankName(request.getBankName());
        account.setBalance(request.getBalance());
        account.setDefault(request.isDefault());

        BankAccount saved = bankAccountRepository.save(account);

        return mapToResponse(saved);
    }

    @Override
    @Transactional
    public void delete(String email, Long id) {
        User user = getUserByEmail(email);

        BankAccount account = bankAccountRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Bank account not found"));

        bankAccountRepository.delete(account);
    }

    private void clearDefaultFlag(Long userId) {
        List<BankAccount> accounts = bankAccountRepository.findByUserIdOrderByIsDefaultDescCreatedAtDesc(userId);
        for (BankAccount acc : accounts) {
            if (acc.isDefault()) {
                acc.setDefault(false);
                bankAccountRepository.save(acc);
            }
        }
    }

    private BankAccountResponse mapToResponse(BankAccount account) {
        return BankAccountResponse.builder()
                .id(account.getId())
                .accountName(account.getAccountName())
                .accountNumber(account.getAccountNumber())
                .bankName(account.getBankName())
                .balance(account.getBalance())
                .isDefault(account.isDefault())
                .createdAt(account.getCreatedAt())
                .build();
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }
}
