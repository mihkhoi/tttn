package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import smartfinance.constant.NotificationType;
import smartfinance.constant.RecurringFrequency;
import smartfinance.dto.request.RecurringTransactionRequest;
import smartfinance.dto.response.RecurringTransactionResponse;
import smartfinance.entity.Category;
import smartfinance.entity.Notification;
import smartfinance.entity.RecurringTransaction;
import smartfinance.entity.Transaction;
import smartfinance.entity.User;
import smartfinance.repository.CategoryRepository;
import smartfinance.repository.NotificationRepository;
import smartfinance.repository.RecurringTransactionRepository;
import smartfinance.repository.TransactionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.RecurringTransactionService;

import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class RecurringTransactionServiceImpl implements RecurringTransactionService {

    private final RecurringTransactionRepository recurringTransactionRepository;
    private final TransactionRepository transactionRepository;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;
    private final NotificationRepository notificationRepository;

    @Override
    @Transactional
    public RecurringTransactionResponse create(String email, RecurringTransactionRequest request) {
        User user = getUserByEmail(email);
        Category category = getCategoryByIdAndUserId(request.getCategoryId(), user.getId());

        RecurringTransaction entity = RecurringTransaction.builder()
                .amount(request.getAmount())
                .description(request.getDescription())
                .frequency(request.getFrequency())
                .nextDate(request.getNextDate())
                .endDate(request.getEndDate())
                .category(category)
                .user(user)
                .build();

        RecurringTransaction saved = recurringTransactionRepository.save(entity);

        return mapToResponse(saved);
    }

    @Override
    public List<RecurringTransactionResponse> getAll(String email) {
        User user = getUserByEmail(email);

        return recurringTransactionRepository.findByUserIdOrderByNextDateAsc(user.getId())
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    public RecurringTransactionResponse getById(String email, Long id) {
        User user = getUserByEmail(email);

        RecurringTransaction entity = recurringTransactionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Recurring transaction not found"));

        return mapToResponse(entity);
    }

    @Override
    @Transactional
    public RecurringTransactionResponse update(String email, Long id, RecurringTransactionRequest request) {
        User user = getUserByEmail(email);

        RecurringTransaction entity = recurringTransactionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Recurring transaction not found"));

        Category category = getCategoryByIdAndUserId(request.getCategoryId(), user.getId());

        entity.setAmount(request.getAmount());
        entity.setDescription(request.getDescription());
        entity.setFrequency(request.getFrequency());
        entity.setNextDate(request.getNextDate());
        entity.setEndDate(request.getEndDate());
        entity.setCategory(category);

        RecurringTransaction saved = recurringTransactionRepository.save(entity);

        return mapToResponse(saved);
    }

    @Override
    @Transactional
    public RecurringTransactionResponse toggleActive(String email, Long id) {
        User user = getUserByEmail(email);

        RecurringTransaction entity = recurringTransactionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Recurring transaction not found"));

        entity.setActive(!entity.isActive());

        RecurringTransaction saved = recurringTransactionRepository.save(entity);

        return mapToResponse(saved);
    }

    @Override
    @Transactional
    public void delete(String email, Long id) {
        User user = getUserByEmail(email);

        RecurringTransaction entity = recurringTransactionRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new RuntimeException("Recurring transaction not found"));

        recurringTransactionRepository.delete(entity);
    }

    @Override
    @Transactional
    public int processDueNow() {
        return processDueTransactions();
    }

    @Transactional
    public int processDueTransactions() {
        List<RecurringTransaction> due = recurringTransactionRepository
                .findByIsActiveTrueAndNextDateLessThanEqual(LocalDate.now());

        for (RecurringTransaction rt : due) {
            Transaction tx = Transaction.builder()
                    .amount(rt.getAmount())
                    .description(rt.getDescription())
                    .transactionDate(LocalDate.now())
                    .category(rt.getCategory())
                    .user(rt.getUser())
                    .build();

            transactionRepository.save(tx);

            Notification notification = Notification.builder()
                    .title("Đã tạo giao dịch định kỳ")
                    .message("Giao dịch \"" + rt.getDescription() + "\" - "
                            + rt.getAmount().setScale(0, java.math.RoundingMode.HALF_UP) + "₫ đã được tạo")
                    .type(NotificationType.SUBSCRIPTION_REMINDER)
                    .isRead(false)
                    .user(rt.getUser())
                    .build();
            notificationRepository.save(notification);

            LocalDate next;
            switch (rt.getFrequency()) {
                case DAILY:
                    next = rt.getNextDate().plusDays(1);
                    break;
                case WEEKLY:
                    next = rt.getNextDate().plusWeeks(1);
                    break;
                case YEARLY:
                    next = rt.getNextDate().plusYears(1);
                    break;
                default:
                    next = rt.getNextDate().plusMonths(1);
            }

            if (rt.getEndDate() != null && next.isAfter(rt.getEndDate())) {
                rt.setActive(false);
            }

            rt.setNextDate(next);
            recurringTransactionRepository.save(rt);
        }
        return due.size();
    }

    private RecurringTransactionResponse mapToResponse(RecurringTransaction entity) {
        return RecurringTransactionResponse.builder()
                .id(entity.getId())
                .amount(entity.getAmount())
                .description(entity.getDescription())
                .frequency(entity.getFrequency().name())
                .nextDate(entity.getNextDate())
                .endDate(entity.getEndDate())
                .isActive(entity.isActive())
                .categoryId(entity.getCategory().getId())
                .categoryName(entity.getCategory().getName())
                .categoryType(entity.getCategory().getType().name())
                .createdAt(entity.getCreatedAt())
                .build();
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }

    private Category getCategoryByIdAndUserId(Long categoryId, Long userId) {
        return categoryRepository.findByIdAndUserId(categoryId, userId)
                .orElseThrow(() -> new RuntimeException("Category not found"));
    }
}
