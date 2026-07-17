package smartfinance.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import smartfinance.entity.BankAccount;

import java.math.BigDecimal;

import java.util.List;
import java.util.Optional;

public interface BankAccountRepository extends JpaRepository<BankAccount, Long> {

    List<BankAccount> findByUserIdOrderByIsDefaultDescCreatedAtDesc(Long userId);

    Optional<BankAccount> findByIdAndUserId(Long id, Long userId);

    @Query("SELECT COALESCE(SUM(b.balance), 0) FROM BankAccount b WHERE b.user.id = :userId")
    BigDecimal sumBalanceByUserId(@Param("userId") Long userId);

    Optional<BankAccount> findByAccountNumberAndUserId(String accountNumber, Long userId);

    Optional<BankAccount> findByAccountNumber(String accountNumber);
}
