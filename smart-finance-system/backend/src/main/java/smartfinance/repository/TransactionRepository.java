package smartfinance.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import smartfinance.constant.CategoryType;
import smartfinance.entity.Transaction;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface TransactionRepository extends JpaRepository<Transaction, Long> {

    List<Transaction> findByUserIdOrderByTransactionDateDescCreatedAtDesc(Long userId);

    Page<Transaction> findByUserId(Long userId, Pageable pageable);

    Optional<Transaction> findByIdAndUserId(Long id, Long userId);

    @Query("""
            SELECT COALESCE(SUM(t.amount), 0)
            FROM Transaction t
            WHERE t.user.id = :userId
              AND t.category.id = :categoryId
              AND t.transactionDate BETWEEN :startDate AND :endDate
            """)
    BigDecimal sumAmountByUserIdAndCategoryIdAndDateRange(
            @Param("userId") Long userId,
            @Param("categoryId") Long categoryId,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    @Query("""
            SELECT COALESCE(SUM(t.amount), 0)
            FROM Transaction t
            WHERE t.user.id = :userId
              AND t.category.type = :type
              AND t.transactionDate BETWEEN :startDate AND :endDate
            """)
    BigDecimal sumAmountByUserIdAndTypeAndDateRange(
            @Param("userId") Long userId,
            @Param("type") CategoryType type,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    @Query("""
            SELECT COUNT(t)
            FROM Transaction t
            WHERE t.user.id = :userId
              AND t.transactionDate BETWEEN :startDate AND :endDate
            """)
    Long countByUserIdAndDateRange(
            @Param("userId") Long userId,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    @Query("""
            SELECT t.category.id, t.category.name, t.category.type, COALESCE(SUM(t.amount), 0)
            FROM Transaction t
            WHERE t.user.id = :userId
              AND t.transactionDate BETWEEN :startDate AND :endDate
            GROUP BY t.category.id, t.category.name, t.category.type
            ORDER BY COALESCE(SUM(t.amount), 0) DESC
            """)
    List<Object[]> getCategoryStatistics(
            @Param("userId") Long userId,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    @Query("""
            SELECT t FROM Transaction t 
            WHERE t.user.id = :userId 
              AND MONTH(t.transactionDate) = :month 
              AND YEAR(t.transactionDate) = :year
            """)
    List<Transaction> findByUserIdAndMonthAndYear(
            @Param("userId") Long userId, 
            @Param("month") int month, 
            @Param("year") int year
    );

    @Query("""
            SELECT t FROM Transaction t 
            WHERE t.user.id = :userId 
              AND MONTH(t.transactionDate) = :month 
              AND YEAR(t.transactionDate) = :year
              AND t.category.id = :categoryId
            """)
    List<Transaction> findByUserIdAndMonthAndYearAndCategoryId(
            @Param("userId") Long userId, 
            @Param("month") int month, 
            @Param("year") int year,
            @Param("categoryId") Long categoryId
    );

    @Query("""
            SELECT t.transactionDate, COALESCE(SUM(t.amount), 0), COUNT(t)
            FROM Transaction t
            WHERE t.user.id = :userId
              AND t.category.type = 'EXPENSE'
              AND MONTH(t.transactionDate) = :month
              AND YEAR(t.transactionDate) = :year
            GROUP BY t.transactionDate
            ORDER BY t.transactionDate ASC
            """)
    List<Object[]> getDailySpending(
            @Param("userId") Long userId,
            @Param("month") int month,
            @Param("year") int year
    );

    Optional<Transaction> findByExternalIdAndSource(String externalId, String source);
}
