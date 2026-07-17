package smartfinance.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import smartfinance.entity.RecurringTransaction;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface RecurringTransactionRepository extends JpaRepository<RecurringTransaction, Long> {

    List<RecurringTransaction> findByUserIdOrderByNextDateAsc(Long userId);

    Optional<RecurringTransaction> findByIdAndUserId(Long id, Long userId);

    List<RecurringTransaction> findByIsActiveTrueAndNextDateLessThanEqual(LocalDate date);

    List<RecurringTransaction> findByIsActiveTrueAndNextDateBetween(LocalDate start, LocalDate end);
}
