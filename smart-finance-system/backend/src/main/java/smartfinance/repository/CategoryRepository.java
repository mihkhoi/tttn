package smartfinance.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import smartfinance.constant.CategoryType;
import smartfinance.entity.Category;

import java.util.List;
import java.util.Optional;

public interface CategoryRepository extends JpaRepository<Category, Long> {

    List<Category> findByUserIdOrderByCreatedAtDesc(Long userId);

    Optional<Category> findByIdAndUserId(Long id, Long userId);

    Optional<Category> findByNameAndUserId(String name, Long userId);

    boolean existsByNameIgnoreCaseAndTypeAndUserId(
            String name,
            CategoryType type,
            Long userId
    );
}