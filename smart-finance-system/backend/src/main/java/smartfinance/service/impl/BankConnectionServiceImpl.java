package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import smartfinance.dto.request.BankConnectionRequest;
import smartfinance.dto.response.BankConnectionResponse;
import smartfinance.entity.BankConnection;
import smartfinance.entity.User;
import smartfinance.repository.BankConnectionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.BankConnectionService;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class BankConnectionServiceImpl implements BankConnectionService {

    private final UserRepository userRepository;
    private final BankConnectionRepository bankConnectionRepository;

    @Override
    @Transactional
    public BankConnectionResponse create(String email, BankConnectionRequest request) {
        User user = getUserByEmail(email);
        BankConnection connection = BankConnection.builder()
                .bankCode(request.getBankCode())
                .bankName(request.getBankName())
                .accountNumber(request.getAccountNumber())
                .accountName(request.getAccountName())
                .connected(true)
                .user(user)
                .build();
        BankConnection saved = bankConnectionRepository.save(connection);
        return toResponse(saved);
    }

    @Override
    @Transactional(readOnly = true)
    public List<BankConnectionResponse> getAll(String email) {
        User user = getUserByEmail(email);
        return bankConnectionRepository.findByUserIdOrderByCreatedAtDesc(user.getId())
                .stream().map(this::toResponse).toList();
    }

    @Override
    @Transactional(readOnly = true)
    public BankConnectionResponse getById(String email, Long id) {
        User user = getUserByEmail(email);
        BankConnection connection = bankConnectionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Bank connection not found"));
        return toResponse(connection);
    }

    @Override
    @Transactional
    public void delete(String email, Long id) {
        User user = getUserByEmail(email);
        BankConnection connection = bankConnectionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Bank connection not found"));
        bankConnectionRepository.delete(connection);
    }

    @Override
    @Transactional
    public String sync(String email, Long id) {
        User user = getUserByEmail(email);
        BankConnection connection = bankConnectionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Bank connection not found"));
        connection.setLastSync(LocalDateTime.now());
        bankConnectionRepository.save(connection);
        return "Đồng bộ thành công từ " + connection.getBankName() + " lúc " + LocalDateTime.now();
    }

    private BankConnectionResponse toResponse(BankConnection connection) {
        return BankConnectionResponse.builder()
                .id(connection.getId())
                .bankCode(connection.getBankCode())
                .bankName(connection.getBankName())
                .accountNumber(connection.getAccountNumber())
                .accountName(connection.getAccountName())
                .connected(connection.isConnected())
                .lastSync(connection.getLastSync())
                .createdAt(connection.getCreatedAt())
                .build();
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }
}
