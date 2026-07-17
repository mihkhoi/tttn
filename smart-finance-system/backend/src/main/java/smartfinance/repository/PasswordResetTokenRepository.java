package smartfinance.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import smartfinance.entity.PasswordResetToken;

import java.time.LocalDateTime;
import java.util.Optional;

public interface PasswordResetTokenRepository extends JpaRepository<PasswordResetToken, Long> {

    Optional<PasswordResetToken> findByEmailAndOtpAndUsedFalseAndExpiryDateAfter(
            String email, String otp, LocalDateTime now
    );

    Optional<PasswordResetToken> findByEmailAndVerifiedTrueAndUsedFalseAndExpiryDateAfter(
            String email, LocalDateTime now
    );

    void deleteByExpiryDateBefore(LocalDateTime before);
}
