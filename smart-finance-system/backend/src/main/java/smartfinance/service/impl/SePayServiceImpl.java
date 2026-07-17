package smartfinance.service.impl;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import smartfinance.constant.CategoryType;
import smartfinance.dto.response.SePayConfigResponse;
import smartfinance.entity.BankAccount;
import smartfinance.entity.Category;
import smartfinance.entity.SePayConfig;
import smartfinance.entity.Transaction;
import smartfinance.entity.User;
import smartfinance.repository.BankAccountRepository;
import smartfinance.repository.CategoryRepository;
import smartfinance.repository.SePayConfigRepository;
import smartfinance.repository.TransactionRepository;
import smartfinance.repository.UserRepository;
import smartfinance.service.SePayService;

import java.math.BigDecimal;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
public class SePayServiceImpl implements SePayService {

    private static final String SEPAY_API_BASE = "https://my.sepay.vn/userapi";
    private static final String SOURCE_SEPAY = "SEPAY";
    private static final String SEPAY_CATEGORY_NAME = "SePay";

    private final SePayConfigRepository sePayConfigRepository;
    private final UserRepository userRepository;
    private final TransactionRepository transactionRepository;
    private final CategoryRepository categoryRepository;
    private final BankAccountRepository bankAccountRepository;

    @Override
    @Transactional
    public SePayConfigResponse saveConfig(String email, String apiToken, String bankAccountNumber, String bankName) {
        User user = getUserByEmail(email);
        SePayConfig config = sePayConfigRepository.findByUserId(user.getId())
                .orElse(SePayConfig.builder().user(user).build());
        config.setApiToken(apiToken);
        config.setBankAccountNumber(bankAccountNumber);
        config.setBankName(bankName);
        return toResponse(sePayConfigRepository.save(config));
    }

    @Override
    @Transactional(readOnly = true)
    public SePayConfigResponse getConfig(String email) {
        User user = getUserByEmail(email);
        return sePayConfigRepository.findByUserId(user.getId())
                .map(this::toResponse)
                .orElse(null);
    }

    @Override
    @Transactional
    public void deleteConfig(String email) {
        User user = getUserByEmail(email);
        sePayConfigRepository.findByUserId(user.getId())
                .ifPresent(sePayConfigRepository::delete);
    }

    @Override
    public List<Map<String, Object>> fetchTransactions(String email, int limit) {
        User user = getUserByEmail(email);
        SePayConfig config = sePayConfigRepository.findByUserId(user.getId())
                .orElseThrow(() -> new RuntimeException("Chưa cấu hình SePay. Vui lòng thêm API token."));

        try {
            String today = LocalDate.now().toString();
            String url = SEPAY_API_BASE + "/transactions/list?limit=" + limit
                    + "&transaction_date_min=" + today;

            HttpClient client = HttpClient.newHttpClient();
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(url))
                    .header("Authorization", "Bearer " + config.getApiToken())
                    .header("Content-Type", "application/json")
                    .GET()
                    .build();

            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());

            if (response.statusCode() != 200) {
                log.error("SePay API error: {} {}", response.statusCode(), response.body());
                throw new RuntimeException("Lỗi từ SePay: " + response.statusCode());
            }

            return parseTransactions(response.body());
        } catch (Exception e) {
            log.error("Failed to fetch SePay transactions", e);
            throw new RuntimeException("Không thể lấy giao dịch từ SePay: " + e.getMessage());
        }
    }

    @Override
    @Transactional
    public String syncTransactions(String email) {
        User user = getUserByEmail(email);
        SePayConfig config = sePayConfigRepository.findByUserId(user.getId())
                .orElseThrow(() -> new RuntimeException("Chưa cấu hình SePay"));

        List<Map<String, Object>> remoteTxns = fetchTransactions(email, 50);
        int newCount = 0;

        for (Map<String, Object> sepayTxn : remoteTxns) {
            String externalId = String.valueOf(sepayTxn.getOrDefault("id", ""));
            if (externalId.isBlank() || "null".equals(externalId)) continue;

            if (transactionRepository.findByExternalIdAndSource(externalId, SOURCE_SEPAY).isPresent()) {
                continue;
            }

            String amountInStr = (String) sepayTxn.getOrDefault("amount_in", "0");
            String amountOutStr = (String) sepayTxn.getOrDefault("amount_out", "0");
            BigDecimal amountIn = parseAmount(amountInStr);
            BigDecimal amountOut = parseAmount(amountOutStr);

            boolean isIncome = amountIn.compareTo(BigDecimal.ZERO) > 0;
            BigDecimal amount = isIncome ? amountIn : amountOut;
            if (amount.compareTo(BigDecimal.ZERO) <= 0) continue;

            CategoryType type = isIncome ? CategoryType.INCOME : CategoryType.EXPENSE;
            Category category = getOrCreateSePayCategory(user, type);

            String description = (String) sepayTxn.getOrDefault("description", "");
            String dateStr = (String) sepayTxn.getOrDefault("transaction_date", "");
            LocalDate txnDate = parseTransactionDate(dateStr);

            BankAccount bankAccount = null;
            String accountNumber = (String) sepayTxn.getOrDefault("bank_account_number", "");
            if (!accountNumber.isBlank()) {
                bankAccount = bankAccountRepository
                        .findByAccountNumberAndUserId(accountNumber, user.getId())
                        .orElse(null);
            }

            Transaction transaction = Transaction.builder()
                    .amount(amount)
                    .description(description)
                    .transactionDate(txnDate)
                    .category(category)
                    .user(user)
                    .bankAccount(bankAccount)
                    .externalId(externalId)
                    .source(SOURCE_SEPAY)
                    .currency("VND")
                    .build();

            transactionRepository.save(transaction);
            newCount++;
        }

        return "Đồng bộ thành công! Đã thêm " + newCount + " giao dịch mới từ SePay (bỏ qua "
                + (remoteTxns.size() - newCount) + " giao dịch đã có).";
    }

    private Category getOrCreateSePayCategory(User user, CategoryType type) {
        Optional<Category> existing = categoryRepository.findByNameAndUserId(SEPAY_CATEGORY_NAME, user.getId());
        if (existing.isPresent()) {
            Category cat = existing.get();
            if (cat.getType() != type) {
                cat.setType(type);
                return categoryRepository.save(cat);
            }
            return cat;
        }
        Category category = Category.builder()
                .name(SEPAY_CATEGORY_NAME)
                .type(type)
                .user(user)
                .build();
        return categoryRepository.save(category);
    }

    private BigDecimal parseAmount(String str) {
        if (str == null || str.isBlank()) return BigDecimal.ZERO;
        try {
            String cleaned = str.replaceAll("[^0-9.]", "");
            return new BigDecimal(cleaned);
        } catch (Exception e) {
            return BigDecimal.ZERO;
        }
    }

    private LocalDate parseTransactionDate(String dateStr) {
        if (dateStr == null || dateStr.isBlank()) return LocalDate.now();
        try {
            String trimmed = dateStr.trim();
            if (trimmed.contains(" ")) {
                return LocalDate.parse(trimmed.split(" ")[0]);
            }
            return LocalDate.parse(trimmed);
        } catch (Exception e) {
            return LocalDate.now();
        }
    }

    @Override
    @Transactional
    public String processWebhook(String rawBody) {
        try {
            List<Map<String, Object>> txns = parseTopLevelTransaction(rawBody);
            if (txns.isEmpty()) {
                Map<String, Object> single = parseJsonObjectWrapped(rawBody);
                if (!single.isEmpty() && single.containsKey("id")) {
                    txns.add(single);
                }
            }

            int saved = 0;
            for (Map<String, Object> sepayTxn : txns) {
                String externalId = String.valueOf(sepayTxn.getOrDefault("id", ""));
                if (externalId.isBlank() || "null".equals(externalId)) continue;

                if (transactionRepository.findByExternalIdAndSource(externalId, SOURCE_SEPAY).isPresent()) {
                    continue;
                }

                String accountNumber = (String) sepayTxn.getOrDefault("bank_account_number", "");
                if (accountNumber.isBlank()) continue;

                User user = bankAccountRepository
                        .findByAccountNumber(accountNumber)
                        .map(BankAccount::getUser)
                        .orElse(null);

                if (user == null) {
                    log.warn("No user found for SePay webhook bank account: {}", accountNumber);
                    continue;
                }

                String amountInStr = (String) sepayTxn.getOrDefault("amount_in", "0");
                String amountOutStr = (String) sepayTxn.getOrDefault("amount_out", "0");
                BigDecimal amountIn = parseAmount(amountInStr);
                BigDecimal amountOut = parseAmount(amountOutStr);

                boolean isIncome = amountIn.compareTo(BigDecimal.ZERO) > 0;
                BigDecimal amount = isIncome ? amountIn : amountOut;
                if (amount.compareTo(BigDecimal.ZERO) <= 0) continue;

                CategoryType type = isIncome ? CategoryType.INCOME : CategoryType.EXPENSE;
                Category category = getOrCreateSePayCategory(user, type);

                String description = (String) sepayTxn.getOrDefault("description", "");
                String dateStr = (String) sepayTxn.getOrDefault("transaction_date", "");
                LocalDate txnDate = parseTransactionDate(dateStr);

                BankAccount bankAccount = bankAccountRepository
                        .findByAccountNumberAndUserId(accountNumber, user.getId())
                        .orElse(null);

                Transaction transaction = Transaction.builder()
                        .amount(amount)
                        .description(description)
                        .transactionDate(txnDate)
                        .category(category)
                        .user(user)
                        .bankAccount(bankAccount)
                        .externalId(externalId)
                        .source(SOURCE_SEPAY)
                        .currency("VND")
                        .build();

                transactionRepository.save(transaction);
                saved++;
            }

            return "Đã xử lý webhook: thêm " + saved + " giao dịch mới.";
        } catch (Exception e) {
            log.error("Failed to process SePay webhook", e);
            throw new RuntimeException("Không thể xử lý webhook SePay: " + e.getMessage());
        }
    }

    private Map<String, Object> parseJsonObjectWrapped(String json) {
        int start = json.indexOf('{');
        if (start < 0) return Map.of();
        int depth = 0;
        int end = -1;
        for (int i = start; i < json.length(); i++) {
            char c = json.charAt(i);
            if (c == '{') depth++;
            else if (c == '}') {
                depth--;
                if (depth == 0) { end = i; break; }
            }
        }
        if (end < 0) return Map.of();
        return parseJsonObject(json.substring(start + 1, end));
    }

    private List<Map<String, Object>> parseTopLevelTransaction(String json) {
        try {
            int transactionsStart = json.indexOf("\"transactions\"");
            if (transactionsStart < 0) return List.of();

            int arrayStart = json.indexOf('[', transactionsStart);
            if (arrayStart < 0) return List.of();

            int depth = 0;
            int arrayEnd = -1;
            for (int i = arrayStart; i < json.length(); i++) {
                char c = json.charAt(i);
                if (c == '[') depth++;
                else if (c == ']') {
                    depth--;
                    if (depth == 0) { arrayEnd = i; break; }
                }
            }
            if (arrayEnd < 0) return List.of();

            String arrayContent = json.substring(arrayStart + 1, arrayEnd);
            List<Map<String, Object>> items = new ArrayList<>();
            int i = 0;
            while (i < arrayContent.length()) {
                while (i < arrayContent.length() && arrayContent.charAt(i) != '{') i++;
                if (i >= arrayContent.length()) break;

                int objDepth = 0;
                int objEnd = i;
                for (int j = i; j < arrayContent.length(); j++) {
                    char c = arrayContent.charAt(j);
                    if (c == '{') objDepth++;
                    else if (c == '}') {
                        objDepth--;
                        if (objDepth == 0) { objEnd = j; break; }
                    }
                }
                if (objEnd <= i) break;

                String objJson = arrayContent.substring(i + 1, objEnd);
                items.add(parseJsonObject(objJson));
                i = objEnd + 1;
            }
            return items;
        } catch (Exception e) {
            log.warn("Failed to parse top-level SePay transaction JSON", e);
            return List.of();
        }
    }

    private List<Map<String, Object>> parseTransactions(String json) {
        List<Map<String, Object>> result = new ArrayList<>();
        try {
            int transactionsStart = json.indexOf("\"transactions\"");
            if (transactionsStart < 0) return result;

            int arrayStart = json.indexOf('[', transactionsStart);
            if (arrayStart < 0) return result;

            int depth = 0;
            int arrayEnd = -1;
            for (int i = arrayStart; i < json.length(); i++) {
                char c = json.charAt(i);
                if (c == '[') depth++;
                else if (c == ']') {
                    depth--;
                    if (depth == 0) { arrayEnd = i; break; }
                }
            }
            if (arrayEnd < 0) return result;

            String arrayContent = json.substring(arrayStart + 1, arrayEnd);
            result.addAll(parseJsonArray(arrayContent));
        } catch (Exception e) {
            log.warn("Failed to parse SePay transactions JSON", e);
        }
        return result;
    }

    private List<Map<String, Object>> parseJsonArray(String arrayContent) {
        List<Map<String, Object>> items = new ArrayList<>();
        int i = 0;
        while (i < arrayContent.length()) {
            while (i < arrayContent.length() && arrayContent.charAt(i) != '{') i++;
            if (i >= arrayContent.length()) break;

            int depth = 0;
            int end = i;
            for (int j = i; j < arrayContent.length(); j++) {
                char c = arrayContent.charAt(j);
                if (c == '{') depth++;
                else if (c == '}') {
                    depth--;
                    if (depth == 0) { end = j; break; }
                }
            }
            if (end <= i) break;

            String objJson = arrayContent.substring(i + 1, end);
            items.add(parseJsonObject(objJson));
            i = end + 1;
        }
        return items;
    }

    private Map<String, Object> parseJsonObject(String objContent) {
        Map<String, Object> map = new LinkedHashMap<>();
        int i = 0;
        while (i < objContent.length()) {
            while (i < objContent.length() && objContent.charAt(i) != '"') i++;
            if (i >= objContent.length()) break;

            int keyStart = i + 1;
            int keyEnd = objContent.indexOf('"', keyStart);
            if (keyEnd < 0) break;
            String key = objContent.substring(keyStart, keyEnd);

            int colonPos = objContent.indexOf(':', keyEnd + 1);
            if (colonPos < 0) break;

            i = colonPos + 1;
            while (i < objContent.length() && objContent.charAt(i) == ' ') i++;
            if (i >= objContent.length()) break;

            if (objContent.charAt(i) == '"') {
                int valStart = i + 1;
                int valEnd = valStart;
                while (valEnd < objContent.length()) {
                    if (objContent.charAt(valEnd) == '\\') valEnd += 2;
                    else if (objContent.charAt(valEnd) == '"') break;
                    else valEnd++;
                }
                String value = objContent.substring(valStart, valEnd);
                map.put(key, value);
                i = valEnd + 1;
            } else {
                int valEnd = i;
                while (valEnd < objContent.length() && objContent.charAt(valEnd) != ',' && objContent.charAt(valEnd) != '}') valEnd++;
                String value = objContent.substring(i, valEnd).trim();
                map.put(key, value);
                i = valEnd;
            }
        }
        return map;
    }

    private SePayConfigResponse toResponse(SePayConfig config) {
        return SePayConfigResponse.builder()
                .id(config.getId())
                .apiToken(maskToken(config.getApiToken()))
                .bankAccountNumber(config.getBankAccountNumber())
                .bankName(config.getBankName())
                .createdAt(config.getCreatedAt())
                .updatedAt(config.getUpdatedAt())
                .build();
    }

    private String maskToken(String token) {
        if (token == null || token.length() < 8) return token;
        return token.substring(0, 4) + "****" + token.substring(token.length() - 4);
    }

    private User getUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }
}
