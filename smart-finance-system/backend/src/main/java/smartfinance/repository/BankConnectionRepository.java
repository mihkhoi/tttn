package smartfinance.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import smartfinance.entity.BankConnection;

import java.util.List;
import java.util.Optional;

public interface BankConnectionRepository extends JpaRepository<BankConnection, Long> {
    List<BankConnection> findByUserIdOrderByCreatedAtDesc(Long userId);
    Optional<BankConnection> findByIdAndUserId(Long id, Long userId);
    List<BankConnection> findByUserIdAndConnectedTrue(Long userId);
}
