package smartfinance.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import smartfinance.entity.SePayConfig;
import java.util.Optional;

public interface SePayConfigRepository extends JpaRepository<SePayConfig, Long> {
    Optional<SePayConfig> findByUserId(Long userId);
}
