# PROJECT_MASTER_SPEC

## 1. Thông tin dự án

- **Tên đề tài:** Hệ thống quản lý chi tiêu cá nhân thông minh đa nền tảng
- **Mô tả ngắn:** Ứng dụng quản lý thu chi chạy trên **mobile** và **web**, dùng chung **backend API**, tích hợp **AI** để phân loại giao dịch và dự đoán chi tiêu.
- **Mục tiêu:** Xây dựng một hệ thống thực tế, dễ demo, có tính học thuật đủ mạnh để làm đồ án tốt nghiệp.

---

## 2. Công nghệ chốt cuối cùng

### 2.1 Frontend

- **Framework:** Flutter
- **Phạm vi:**
  - Mobile app
  - Web app

- **Phiên bản hiện tại đang dùng:** Flutter 3.35.6 stable
- **Ngôn ngữ:** Dart

### 2.2 Backend

- **Ngôn ngữ:** Java
- **JDK hiện tại đang dùng:** Java 25.0.1 LTS
- **Framework:** Spring Boot 4.0.6
- **Build tool:** Maven
- **Kiến trúc:** RESTful API + Layered Architecture

### 2.3 AI Service

- **Ngôn ngữ:** Python
- **Khuyến nghị:** Python 3.14 stable trong virtual environment riêng
- **Framework API:** FastAPI
- **ML library:** scikit-learn

### 2.4 Database

- **DBMS:** PostgreSQL
- **Công cụ quản trị:** pgAdmin 4

### 2.5 Security

- JWT Authentication
- Role-based access cơ bản nếu cần mở rộng

### 2.6 Testing

- **Backend test:** JUnit 5, Mockito, Spring Boot Test
- **API test:** Postman / Bruno / REST Client
- **Flutter test:** flutter test
- **AI test:** accuracy, confusion matrix, MAE / RMSE

---

## 3. Lý do chọn công nghệ

### Flutter

- 1 codebase cho mobile + web
- Giảm khối lượng làm frontend
- Dễ đồng bộ UI

### Java Spring Boot

- Kiến trúc mạnh, phù hợp đồ án
- Dễ tổ chức Controller / Service / Repository
- Hỗ trợ tốt cho auth, validation, API, database

### PostgreSQL

- Ổn định, sạch stack hơn XAMPP
- Phù hợp backend Java
- Hỗ trợ tốt cho query, thống kê, mở rộng

### Python FastAPI

- Tách riêng AI service cho dễ phát triển
- Dễ tích hợp mô hình ML
- Triển khai API cho AI đơn giản

---

## 4. Chức năng hệ thống

### 4.1 Mobile app

- Đăng ký
- Đăng nhập
- Quên mật khẩu (có thể thêm sau)
- Thêm giao dịch thu / chi
- Sửa giao dịch
- Xóa giao dịch
- Xem lịch sử giao dịch
- Xem thống kê cơ bản
- Xem ngân sách theo tháng
- Xem cảnh báo vượt ngân sách

### 4.2 Web app

- Dashboard tổng quan
- Biểu đồ chi tiết theo tháng / danh mục
- Quản lý giao dịch
- Quản lý ngân sách
- Theo dõi mục tiêu tiết kiệm
- Xem dự đoán chi tiêu
- Xem gợi ý tài chính cơ bản
- Xuất báo cáo (nếu kịp)

### 4.3 Backend API

- Xác thực người dùng
- Quản lý hồ sơ người dùng
- Quản lý danh mục giao dịch
- Quản lý giao dịch
- Quản lý ngân sách
- Tổng hợp báo cáo
- Kết nối AI service

### 4.4 AI service

- Phân loại giao dịch tự động từ mô tả
- Dự đoán chi tiêu tháng sau
- Gợi ý điều chỉnh ngân sách cơ bản

---

## 5. Design pattern chốt

- **Layered Architecture**
  - Controller
  - Service
  - Repository

- **DTO Pattern**
- **Strategy Pattern** cho AI
- **Factory Pattern** nếu cần chọn nhiều chiến lược AI
- **Event / Observer Pattern** cho cảnh báo
- **Transactional** cho các nghiệp vụ quan trọng

---

## 6. Dependencies dự kiến

### 6.1 Backend - `pom.xml`

- spring-boot-starter-web
- spring-boot-starter-data-jpa
- spring-boot-starter-security
- spring-boot-starter-validation
- spring-boot-starter-test
- postgresql
- lombok
- jjwt hoặc thư viện JWT tương đương
- mapstruct (tùy chọn)

### 6.2 AI Service - `requirements.txt`

- fastapi
- uvicorn
- scikit-learn
- pandas
- numpy
- joblib
- pydantic

### 6.3 Flutter - `pubspec.yaml`

- dio
- provider hoặc riverpod
- go_router
- fl_chart
- shared_preferences
- intl
- freezed / json_serializable (tùy chọn)

---

## 7. Danh sách hàm / module nghiệp vụ dự kiến

### 7.1 Auth

- `register()`
- `login()`
- `refreshToken()`
- `logout()`

### 7.2 User

- `getProfile()`
- `updateProfile()`
- `changePassword()`

### 7.3 Category

- `createCategory()`
- `updateCategory()`
- `deleteCategory()`
- `getCategories()`

### 7.4 Transaction

- `createTransaction()`
- `updateTransaction()`
- `deleteTransaction()`
- `getTransactionById()`
- `getTransactionsByUser()`
- `filterTransactions()`
- `classifyTransaction()`

### 7.5 Budget

- `createBudget()`
- `updateBudget()`
- `deleteBudget()`
- `getBudgetsByMonth()`
- `checkBudgetExceeded()`

### 7.6 Report

- `getDashboardSummary()`
- `getMonthlyReport()`
- `getCategoryStatistics()`
- `getCashFlowReport()`

### 7.7 AI

- `predictNextMonthExpense()`
- `classifyExpenseDescription()`
- `generateSavingSuggestion()`

---

## 8. API endpoints dự kiến

### Auth

- `POST /api/auth/register`
- `POST /api/auth/login`
- `POST /api/auth/refresh`
- `POST /api/auth/logout`

### Users

- `GET /api/users/me`
- `PUT /api/users/me`
- `PUT /api/users/change-password`

### Categories

- `GET /api/categories`
- `POST /api/categories`
- `PUT /api/categories/{id}`
- `DELETE /api/categories/{id}`

### Transactions

- `GET /api/transactions`
- `GET /api/transactions/{id}`
- `POST /api/transactions`
- `PUT /api/transactions/{id}`
- `DELETE /api/transactions/{id}`
- `POST /api/transactions/classify`

### Budgets

- `GET /api/budgets`
- `POST /api/budgets`
- `PUT /api/budgets/{id}`
- `DELETE /api/budgets/{id}`
- `GET /api/budgets/status`

### Reports

- `GET /api/reports/dashboard`
- `GET /api/reports/monthly`
- `GET /api/reports/categories`
- `GET /api/reports/cashflow`

### AI

- `POST /api/ai/classify`
- `POST /api/ai/predict`
- `POST /api/ai/suggest`

---

## 9. Cấu trúc thư mục tổng thể đề xuất

```text
smart-finance-system/
├── mobile_web_app/
│   ├── lib/
│   │   ├── core/
│   │   ├── config/
│   │   ├── models/
│   │   ├── services/
│   │   ├── providers/
│   │   ├── screens/
│   │   ├── widgets/
│   │   └── main.dart
│   ├── test/
│   └── pubspec.yaml
│
├── backend/
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/project/smartfinance/
│   │   │   │   ├── config/
│   │   │   │   ├── controller/
│   │   │   │   ├── dto/
│   │   │   │   ├── entity/
│   │   │   │   ├── repository/
│   │   │   │   ├── service/
│   │   │   │   ├── mapper/
│   │   │   │   ├── security/
│   │   │   │   ├── exception/
│   │   │   │   └── SmartFinanceApplication.java
│   │   │   └── resources/
│   │   │       ├── application.yml
│   │   │       └── data.sql
│   │   └── test/
│   └── pom.xml
│
├── ai_service/
│   ├── app/
│   │   ├── api/
│   │   ├── models/
│   │   ├── services/
│   │   ├── schemas/
│   │   └── main.py
│   ├── notebooks/
│   ├── requirements.txt
│   └── saved_models/
│
├── docs/
│   ├── ERD/
│   ├── API/
│   ├── diagrams/
│   └── reports/
│
└── PROJECT_MASTER_SPEC.md
```

---

## 10. Cấu trúc package backend chi tiết hơn

```text
com.project.smartfinance
├── config
├── controller
├── dto
│   ├── request
│   └── response
├── entity
├── repository
├── service
│   ├── impl
│   └── strategy
├── mapper
├── security
├── exception
├── util
└── constant
```

---

## 11. Database tables dự kiến

- `users`
- `categories`
- `transactions`
- `budgets`
- `saving_goals`
- `ai_predictions`

---

## 12. Kế hoạch test

### 12.1 Backend

- Unit test cho service
- Unit test cho utility / validator
- Integration test cho controller + repository
- Security test cơ bản cho auth

### 12.2 Flutter

- Widget test cho các màn hình chính
- Test validation form
- Test luồng đăng nhập cơ bản

### 12.3 AI

- Test dữ liệu đầu vào
- Test accuracy của model phân loại
- Test sai số dự đoán chi tiêu
- Test API trả dữ liệu đúng format

### 12.4 Danh sách chức năng cần có test case

- Đăng ký
- Đăng nhập
- Tạo giao dịch
- Sửa giao dịch
- Xóa giao dịch
- Tạo ngân sách
- Cảnh báo vượt ngân sách
- Phân loại giao dịch
- Dự đoán chi tiêu

---

## 13. Quy tắc cập nhật file này

- Mỗi lần thêm module mới, cập nhật mục **chức năng**
- Mỗi lần thêm thư viện mới, cập nhật mục **dependencies**
- Mỗi lần đổi cấu trúc thư mục, cập nhật mục **cấu trúc file**
- Mỗi lần thêm API, cập nhật mục **API endpoints**
- Mỗi lần thêm phần kiểm thử, cập nhật mục **test**

---

## 14. Trạng thái hiện tại

- [x] Chốt đề tài
- [x] Chốt công nghệ
- [x] Chốt hướng mobile + web
- [x] Chốt backend Java Spring Boot
- [x] Chốt database PostgreSQL
- [x] Chốt AI service Python
- [x] Chốt phần test phải có
- [ ] Chốt ERD chi tiết
- [ ] Chốt API request/response detail
- [ ] Chốt UI sitemap
- [ ] Chốt timeline làm việc

---

## 15. Ghi chú

Đây là file tổng hợp gốc của dự án. Từ các lần làm việc tiếp theo, mọi thay đổi về công nghệ, hàm, dependencies, cấu trúc file, API và test sẽ được cập nhật lại vào file này.

---

## 16. Hướng dẫn triển khai từng bước

### Bước 1. Chuẩn bị môi trường

- Cài và kiểm tra:
  - Java 25.0.1 LTS
  - Maven
  - Flutter 3.35.6 stable
  - PostgreSQL
  - pgAdmin 4
  - Python 3.14 stable
  - IDE: IntelliJ IDEA hoặc VS Code

- Kiểm tra nhanh bằng lệnh:
  - `java --version`
  - `mvn -version`
  - `flutter --version`
  - `python --version`

### Bước 2. Tạo cấu trúc thư mục tổng dự án

Tạo thư mục gốc:

- `smart-finance-system/`
  - `backend/`
  - `mobile_web_app/`
  - `ai_service/`
  - `docs/`

### Bước 3. Tạo backend Spring Boot

- Tạo project Maven Spring Boot
- Chọn dependencies ban đầu:
  - Spring Web
  - Spring Data JPA
  - Spring Security
  - Validation
  - PostgreSQL Driver
  - Lombok
  - Spring Boot Test

- Tạo package cơ bản:
  - controller
  - service
  - repository
  - entity
  - dto
  - config
  - security
  - exception

### Bước 4. Cấu hình PostgreSQL

- Tạo database, ví dụ: `smart_finance_db`
- Tạo user và password nếu cần
- Cấu hình `application.yml` hoặc `application.properties`
- Kết nối backend với PostgreSQL
- Chạy thử project để chắc chắn kết nối DB thành công

### Bước 5. Dựng module Auth

- Tạo entity `User`
- Tạo API:
  - đăng ký
  - đăng nhập

- Cấu hình Spring Security + JWT
- Test API bằng Postman

### Bước 6. Dựng module Category

- Tạo entity `Category`
- CRUD danh mục thu / chi
- Tạo dữ liệu mẫu cho các category cơ bản:
  - Ăn uống
  - Đi lại
  - Nhà ở
  - Giải trí
  - Học tập
  - Lương / thu nhập

### Bước 7. Dựng module Transaction

- Tạo entity `Transaction`
- Tạo API:
  - thêm giao dịch
  - sửa giao dịch
  - xóa giao dịch
  - lấy chi tiết giao dịch
  - lọc danh sách giao dịch

- Viết validation cho amount, date, type

### Bước 8. Dựng module Budget

- Tạo entity `Budget`
- API tạo và cập nhật ngân sách theo tháng
- Tính trạng thái đã dùng bao nhiêu phần trăm
- Cảnh báo vượt ngân sách

### Bước 9. Dựng module Report

- API dashboard tổng quan
- API thống kê theo tháng
- API thống kê theo danh mục
- API cash flow

### Bước 10. Tạo AI service bằng FastAPI

- Tạo virtual environment riêng
- Cài:
  - fastapi
  - uvicorn
  - scikit-learn
  - pandas
  - numpy
  - joblib

- Tạo API:
  - classify transaction
  - predict expense
  - suggest saving

### Bước 11. Kết nối backend Java với AI service

- Trong backend tạo service gọi HTTP sang FastAPI
- Khi thêm transaction có mô tả, có thể gọi AI để gợi ý category
- Khi mở dashboard, có thể gọi AI để lấy dự đoán chi tiêu

### Bước 12. Tạo Flutter app

- Tạo project Flutter
- Cấu trúc thư mục:
  - screens
  - widgets
  - services
  - models
  - providers

- Kết nối API backend

### Bước 13. Làm giao diện màn hình chính

- Splash / Login / Register
- Home dashboard
- Transaction list
- Add transaction
- Budget screen
- Report screen
- Profile screen

### Bước 14. Hoàn thiện luồng mobile + web

- Mobile tập trung nhập liệu nhanh
- Web tập trung dashboard và báo cáo
- Dùng chung API backend

### Bước 15. Làm test

- Backend:
  - unit test service
  - integration test controller
  - auth test

- Flutter:
  - form validation test
  - widget test cơ bản

- AI:
  - accuracy test
  - lỗi đầu vào
  - format response

### Bước 16. Chuẩn bị dữ liệu demo

- Tạo tài khoản mẫu
- Tạo category mẫu
- Tạo khoảng 30–50 giao dịch mẫu
- Tạo ngân sách mẫu
- Tạo vài kết quả AI mẫu

### Bước 17. Hoàn thiện tài liệu

- ERD
- Use case
- Sequence diagram
- Kiến trúc hệ thống
- Danh sách API
- Test case
- Hướng dẫn cài đặt

### Bước 18. Chuẩn bị demo và bảo vệ

- Demo đăng nhập
- Demo thêm giao dịch
- Demo dashboard
- Demo cảnh báo ngân sách
- Demo AI phân loại giao dịch
- Demo dự đoán chi tiêu

---

## 17. Thứ tự ưu tiên triển khai

1. Backend + Database
2. Auth
3. Transaction
4. Budget
5. Report
6. AI service
7. Flutter UI
8. Test
9. Tài liệu

---

## 18. Mốc triển khai gần nhất

- [x] Tạo project backend Spring Boot
- [x] Tạo database PostgreSQL
- [x] Cấu hình kết nối DB
- [x] Tạo package structure backend
- [x] Tạo health check API
- [x] Tạo module Auth cơ bản
- [x] Tạo Global Exception Handler
- [x] Tạo JWT token khi register/login
- [x] Tạo JWT Authentication Filter
- [x] Tạo API `/api/users/me`
- [x] Tạo module Category
- [x] Tạo module Transaction
- [x] Tạo module Budget
- [x] Tạo module Report / Dashboard
- [x] Tạo Flutter project skeleton
- [x] Kết nối Flutter với Auth API
- [x] Kết nối Flutter với Dashboard Report API
- [x] Tạo màn hình Category Flutter
- [x] Tạo màn hình Transaction Flutter
- [x] Tạo màn hình Budget Flutter
- [x] Tạo AI service Python FastAPI
- [x] Test API AI bằng Postman
- [x] Tích hợp AI service với backend Java
- [x] Tích hợp gợi ý category AI vào Flutter Transaction
- [x] Nâng cấp AI category matching trong Flutter
- [ ] Viết test backend
  - [x] AuthServiceImplTest
  - [x] CategoryServiceImplTest
  - [x] TransactionServiceImplTest
  - [x] BudgetServiceImplTest
  - [x] ReportServiceImplTest
  - [x] AiServiceImplTest
  - [x] AuthControllerIntegrationTest
  - [ ] Test Documentation for Report

---

## 19. Bước backend đã hoàn thành: package structure + health check

### Trạng thái

- Backend đã chạy thành công.
- API health check đã chạy được.
- Spring Security tạm thời đã cho phép gọi `/api/health`.

---

## 20. Bước backend đã hoàn thành: Auth cơ bản

### Trạng thái

- Đăng ký tài khoản đã chạy được.
- Đăng nhập đã chạy được.
- Password đã được mã hóa bằng BCrypt.
- API `/api/auth/register` và `/api/auth/login` đã test được bằng Postman.

---

## 21. Bước backend đã hoàn thành: Global Exception Handler

### Trạng thái

- API lỗi đã trả JSON rõ ràng.
- Validation error đã được chuẩn hóa.
- Runtime error như email trùng đã được xử lý.

---

## 22. Bước backend đã hoàn thành một phần: JWT token

### Trạng thái

- API register đã trả `accessToken`.
- API login đã trả `accessToken`.
- `AuthResponse` đã có `accessToken` và `tokenType`.

---

## 23. Bước backend đã hoàn thành: JWT Authentication Filter + API Users Me

### Trạng thái

- Login đã trả access token.
- JWT filter đã đọc Bearer Token.
- API `/api/users/me` đã trả thông tin user hiện tại khi gửi token hợp lệ.

---

## 24. Bước backend đã hoàn thành: Category Module

### Trạng thái

- Tạo danh mục thu/chi đã chạy được.
- Lấy danh sách danh mục đã chạy được.
- Lấy chi tiết, cập nhật và xóa danh mục đã chạy được.
- Tất cả API category đã yêu cầu Bearer Token.

---

## 25. Bước backend đã hoàn thành: Transaction Module

### Trạng thái

- Tạo giao dịch thu/chi đã chạy được.
- Lấy danh sách giao dịch đã chạy được.
- Lấy chi tiết, cập nhật và xóa giao dịch đã chạy được.
- Transaction đã liên kết với user và category.
- Type của transaction được suy ra từ type của category.

---

## 26. Bước backend đã hoàn thành: Budget Module

### Trạng thái

- Tạo ngân sách theo tháng và danh mục đã chạy được.
- Lấy danh sách budget theo `year` và `month` đã chạy được.
- Lấy chi tiết, cập nhật và xóa budget đã chạy được.
- Budget đã tính được `spentAmount`, `remainingAmount`, `usedPercentage`, `exceeded`.

---

## 27. Bước backend đã hoàn thành: Report / Dashboard Module

### Trạng thái

- Dashboard summary đã có API tổng thu, tổng chi, số dư và số giao dịch.
- Category statistics đã có API thống kê theo danh mục.
- API report đã dùng Bearer Token.

---

## 28. Bước đã hoàn thành: Flutter Project Skeleton

### Trạng thái

- Đã tạo project Flutter dùng chung cho mobile và web.
- Đã cài các package frontend cơ bản.
- Đã tạo cấu trúc thư mục Flutter.
- Đã tạo `ApiClient` bằng Dio.

---

## 29. Bước đã hoàn thành: Flutter Auth Integration

### Trạng thái

- Flutter đã gọi được API login/register.
- Access token đã được lưu bằng `shared_preferences`.
- Login/Register đã chuyển được sang dashboard tạm thời.
- Backend đã cấu hình CORS cho Flutter Web.

---

## 30. Bước đã hoàn thành: Flutter Dashboard Report Integration

### Trạng thái

- Flutter đã gọi được API dashboard report.
- Dashboard hiển thị tổng thu, tổng chi, số dư và số giao dịch.
- Dashboard hiển thị thống kê theo danh mục.

---

## 31. Bước đã hoàn thành: Flutter Category Management

### Trạng thái

- Flutter đã lấy được danh sách category.
- Flutter đã tạo, sửa, xóa category qua API backend.
- Dashboard đã có nút chuyển sang màn hình Categories.

---

## 32. Bước đã hoàn thành: Flutter Transaction Management

### Trạng thái

- Flutter đã lấy được danh sách transaction.
- Flutter đã tạo, sửa, xóa transaction qua API backend.
- Dashboard đã có nút chuyển sang màn hình Transactions.
- Dashboard có thể refresh lại số liệu sau khi quay về từ màn hình Transactions.

---

## 33. Bước đã hoàn thành: Flutter Budget Management

### Trạng thái

- Flutter đã lấy được danh sách budget theo tháng.
- Flutter đã tạo, sửa, xóa budget qua API backend.
- Budget screen đã hiển thị limitAmount, spentAmount, remainingAmount, usedPercentage và exceeded.
- Dashboard đã có nút chuyển sang màn hình Budgets.

---

## 34. Bước tiếp theo: AI Service Python

### Mục tiêu

Tạo service AI riêng bằng Python FastAPI để chuẩn bị cho chức năng phân loại giao dịch tự động và dự đoán chi tiêu.

### Giai đoạn đầu

- Tạo project `ai_service`.
- Tạo virtual environment Python.
- Cài FastAPI, Uvicorn, scikit-learn, pandas, numpy, joblib.
- Tạo API health check.
- Tạo API phân loại giao dịch dạng rule-based trước.

### File dự kiến

```text
ai_service/
├── app/
│   ├── api/
│   │   └── routes.py
│   ├── schemas/
│   │   └── classification_schema.py
│   ├── services/
│   │   └── classification_service.py
│   └── main.py
├── requirements.txt
└── README.md
```

### API dự kiến

```text
GET /health
POST /api/classify-transaction
```

### Sau bước này

Backend Java sẽ gọi AI service qua HTTP để lấy category gợi ý khi người dùng nhập mô tả giao dịch.

---

## 35. Bước đã hoàn thành: AI Service Rule-based Classification

### Trạng thái

- AI service FastAPI đã chạy độc lập tại port `8000`.
- API health check đã hoạt động.
- API phân loại giao dịch rule-based đã test được bằng Postman.

### API đã test

```text
GET http://localhost:8000/health
POST http://localhost:8000/api/classify-transaction
```

### Request classify mẫu

```json
{
  "description": "trà sữa 45k"
}
```

### Response classify mẫu

```json
{
  "predictedCategory": "Ăn uống",
  "predictedType": "EXPENSE",
  "confidence": 0.9,
  "matchedKeyword": "trà sữa"
}
```

---

## 36. Bước đã hoàn thành: Spring Boot gọi AI Service

### Trạng thái

- Backend Java đã gọi được AI service Python qua HTTP.
- API backend `/api/ai/classify` đã trả kết quả phân loại giao dịch.
- Postman đã test được luồng: Spring Boot -> FastAPI -> Spring Boot.

### API backend mới

```text
POST /api/ai/classify
```

### Luồng xử lý

```text
Flutter/Postman -> Spring Boot /api/ai/classify -> FastAPI /api/classify-transaction -> Spring Boot -> Response
```

---

## 37. Bước đã hoàn thành: Flutter AI Suggestion trong Transaction Screen

### Trạng thái

- Flutter đã gọi được backend `/api/ai/classify`.
- Backend Java đã gọi được FastAPI AI service.
- Transaction dialog đã có nút gợi ý AI.
- Nếu category AI trả về tồn tại đúng tên, app có thể tự chọn category tương ứng.

---

## 38. Bước đã hoàn thành: Smart Category Matching trong Flutter

### Trạng thái

- Flutter đã có logic match category thông minh hơn.
- App ưu tiên match theo đúng `type`.
- App match được category chính xác hoặc gần đúng.
- Ví dụ AI trả `Ăn uống`, app vẫn có thể chọn `Ăn uống hằng ngày`.

---

## 39. Bước đang triển khai: Backend Testing

### Trạng thái

- AuthServiceImplTest đã chạy pass.
- Các case đã test:
  - Đăng ký thành công.
  - Đăng ký trùng email.
  - Đăng nhập thành công.
  - Đăng nhập sai email/password.

---

## 40. Bước đã hoàn thành: CategoryServiceImplTest

### Trạng thái

- CategoryServiceImplTest đã chạy pass.
- Các case đã test:
  - Tạo category thành công.
  - Tạo category trùng tên và type.
  - Lấy danh sách category theo user.
  - Lấy category theo id thành công.
  - Lấy category không tồn tại.
  - Cập nhật category thành công.
  - Xóa category thành công.

---

## 41. Bước đã hoàn thành: TransactionServiceImplTest

### Trạng thái

- TransactionServiceImplTest đã chạy pass.
- Các case đã test:
  - Tạo transaction thành công.
  - Tạo transaction khi category không tồn tại.
  - Lấy danh sách transaction theo user.
  - Lấy transaction theo id thành công.
  - Lấy transaction không tồn tại.
  - Cập nhật transaction thành công.
  - Xóa transaction thành công.

---

## 42. Bước đã hoàn thành: BudgetServiceImplTest

### Trạng thái

- BudgetServiceImplTest đã chạy pass.
- Các case đã test:
  - Tạo budget thành công.
  - Tạo budget trùng category + year + month.
  - Lấy danh sách budget theo tháng.
  - Lấy budget theo id thành công.
  - Lấy budget không tồn tại.
  - Cập nhật budget thành công.
  - Xóa budget thành công.

---

## 43. Bước đã hoàn thành: ReportServiceImplTest

### Trạng thái

- ReportServiceImplTest đã chạy pass.
- Các case đã test:
  - Dashboard summary trả đúng tổng thu, tổng chi, số dư, tổng giao dịch.
  - Category statistics trả đúng danh sách thống kê theo danh mục.
  - Lỗi khi user không tồn tại.

---

## 44. Bước đã hoàn thành: AiServiceImplTest

### Trạng thái

- AiServiceImplTest đã chạy pass.
- Các case đã test:
  - Gọi AI classify thành công.
  - Khi AI service lỗi hoặc không kết nối được thì backend trả RuntimeException phù hợp.

### Tổng trạng thái backend unit test

```text
AuthServiceImplTest: pass
CategoryServiceImplTest: pass
TransactionServiceImplTest: pass
BudgetServiceImplTest: pass
ReportServiceImplTest: pass
AiServiceImplTest: pass
```

---

## 45. Bước đã hoàn thành: AuthControllerIntegrationTest

### Trạng thái

- AuthControllerIntegrationTest đã chạy pass.
- Đã test API register thành công.
- Đã test API login thành công.
- Đã test validation khi register sai dữ liệu.

---

## 46. Bước đã hoàn thành tạm thời: Backend Testing Foundation

### Trạng thái

- Backend đã có unit test cho các service chính.
- Backend đã có integration test cho Auth Controller.
- Có thể dùng kết quả này để viết chương kiểm thử trong báo cáo.

---

## 47. Bước tiếp theo: UI/UX Upgrade + Extra Features

### Mục tiêu

Nâng cấp giao diện Flutter cho chuyên nghiệp hơn và bổ sung các tính năng giúp hệ thống ấn tượng hơn khi demo tốt nghiệp.

### Nhóm nâng cấp UI cần làm

```text
- Tạo App Theme chung
- Tạo App Shell với Navigation Rail cho web và Bottom Navigation cho mobile
- Làm Dashboard đẹp hơn bằng card thống kê, biểu đồ, danh sách giao dịch gần đây
- Làm form thêm/sửa giao dịch đẹp hơn
- Làm empty state, loading state, error state rõ ràng
- Chuẩn hóa màu cho INCOME, EXPENSE, budget exceeded
```

### Nhóm tính năng nên bổ sung

```text
- Lọc giao dịch theo tháng/năm
- Tìm kiếm giao dịch theo mô tả
- Lọc giao dịch theo category/type
- Giao dịch gần đây trên Dashboard
- Cảnh báo ngân sách vượt hạn mức
- AI gợi ý category khi nhập mô tả giao dịch
- Tổng hợp dữ liệu theo tháng
- Xuất báo cáo CSV hoặc PDF ở giai đoạn sau
```

### Ưu tiên triển khai

1. App Theme + App Shell Navigation
2. Dashboard UI nâng cấp
3. Transaction filter/search
4. Recent transactions trên Dashboard
5. Budget alert UI
6. Export report nếu còn thời gian

### File Flutter dự kiến cần tạo/sửa

```text
lib/shared/themes/app_theme.dart
lib/shared/widgets/app_shell.dart
lib/shared/widgets/stat_card.dart
lib/shared/widgets/empty_state.dart
lib/shared/widgets/loading_state.dart
lib/features/dashboard/dashboard_screen.dart
lib/features/transactions/screens/transaction_screen.dart
lib/main.dart
```

### Ghi chú

Nên làm UI/UX trước khi thêm quá nhiều feature mới để app nhìn thống nhất và dễ demo hơn.

---

## 48. Bước định hướng: Practical / Production-ready Roadmap

### Mục tiêu

Đưa hệ thống từ mức chạy demo lên mức có thể sử dụng thực tế cho cá nhân hoặc nhóm nhỏ.

### Các việc cần làm để dùng thực tế

```text
- Tách cấu hình dev/prod bằng environment variables
- Deploy PostgreSQL lên server/cloud
- Deploy backend Spring Boot
- Deploy AI service FastAPI
- Build Flutter Web hoặc APK Android
- Bật HTTPS khi public internet
- Cấu hình CORS theo domain thật nếu có domain
- Không lưu secret/JWT key trong source code
- Thêm database migration bằng Flyway hoặc Liquibase
- Thêm seed dữ liệu category mặc định cho user mới
- Thêm backup database
- Thêm logging và error tracking
- Thêm refresh token hoặc cơ chế hết hạn token hợp lý
- Thêm đổi mật khẩu/quên mật khẩu nếu cần dùng thật
```

### Lộ trình thực tế đề xuất

1. Làm UI/UX đẹp và ổn định trước.
2. Đóng gói local bằng Docker Compose để chạy đủ PostgreSQL + backend + AI service.
3. Build Flutter Web/APK.
4. Demo local hoặc LAN bằng `localhost` / địa chỉ IP máy tính.
5. Nếu có điều kiện mới deploy cloud và gắn domain sau.

### Ghi chú cho báo cáo khi không có domain thật

Không bắt buộc phải có domain thật để báo cáo tốt nghiệp. Có thể trình bày hệ thống ở mức triển khai thử nghiệm/local deployment:

```text
- Backend Spring Boot chạy tại localhost:8080
- AI FastAPI service chạy tại localhost:8000
- PostgreSQL chạy local bằng pgAdmin/PostgreSQL service
- Flutter Web chạy bằng Chrome hoặc build APK Android
- Các API được test bằng Postman
- Hệ thống có khả năng deploy cloud trong hướng phát triển tương lai
```

### Cách ghi trong báo cáo

```text
Do giới hạn về phạm vi thực tập và chi phí triển khai, hệ thống được triển khai thử nghiệm trên môi trường local. Kiến trúc hệ thống vẫn được thiết kế theo hướng tách service, có thể mở rộng để triển khai lên cloud/server thật trong tương lai.
```

### Ghi chú

Với phạm vi thực tập tốt nghiệp, hệ thống có thể được xem là đủ demo thực tế nếu chạy được đủ 3 service, có dữ liệu thật, có tài khoản test, có hướng dẫn chạy và có giao diện rõ ràng.

---

## 49. Bước đang triển khai: Responsive UI cho Android và Web

### Mục tiêu

Nâng cấp Flutter UI để app nhìn chỉnh chu trên cả Android và Web mà không cần domain thật. Hệ thống có thể demo local trên Web và build APK để chạy Android.

### Định hướng responsive

```text
- Web/Desktop: dùng NavigationRail hoặc sidebar bên trái
- Android/Mobile: dùng BottomNavigationBar
- Dùng cùng một codebase Flutter
- UI tự đổi layout theo chiều rộng màn hình
- Card, form, list và dashboard phải co giãn đẹp
```

### UI cần nâng cấp

```text
- App Theme chung
- AppShell responsive
- Dashboard chuyên nghiệp hơn
- Cards tổng thu, tổng chi, số dư, giao dịch
- Recent transactions
- Budget warning cards
- Search/filter trong Transaction
- Dialog thêm/sửa transaction rõ ràng hơn
- Empty state, loading state, error state
```

### Tính năng cần chỉnh chu cho demo thực tế

```text
- Tài khoản đăng nhập thật
- Lưu token và logout ổn định
- Quản lý category
- Quản lý transaction
- Quản lý budget
- Dashboard report theo tháng
- AI gợi ý category
- Filter/search transaction
- Build Flutter Web
- Build Android APK
```

### Không cần domain thật

Báo cáo sẽ trình bày hệ thống triển khai thử nghiệm:

```text
- Web chạy local bằng Chrome
- Android chạy bằng APK hoặc emulator
- Backend chạy localhost/LAN
- AI service chạy localhost/LAN
- PostgreSQL chạy local
```

### Bước hiện tại: App Theme + Responsive AppShell

### File Flutter cần tạo/sửa

```text
lib/shared/themes/app_theme.dart
lib/shared/widgets/app_shell.dart
lib/main.dart
lib/features/auth/screens/login_screen.dart
lib/features/auth/screens/register_screen.dart
lib/features/dashboard/dashboard_screen.dart
```

### Kết quả mong muốn

- App có theme thống nhất.
- Sau khi login/register, người dùng vào AppShell.
- Web/Desktop hiển thị NavigationRail bên trái.
- Android/Mobile hiển thị BottomNavigationBar.
- Dashboard không còn AppBar nhiều nút kiểu demo.

### Sau bước này

Tiếp tục nâng cấp Dashboard UI: stat cards đẹp hơn, recent transactions và budget warnings.

---

## 51. Bước đang triển khai: Dashboard Upgrade

### Mục tiêu

Nâng cấp Dashboard để phù hợp demo thực tế trên Web và Android.

### Tính năng thêm vào Dashboard

```text
- Hiển thị card tổng quan đẹp hơn
- Hiển thị cảnh báo ngân sách vượt hạn mức
- Hiển thị danh sách giao dịch gần đây
- Load đồng thời Report, Transaction và Budget data
- Refresh dashboard cập nhật cả report, transaction và budget
```

### File Flutter cần sửa

```text
lib/features/dashboard/dashboard_screen.dart
```

### Provider sử dụng

```text
ReportProvider
TransactionProvider
BudgetProvider
AuthProvider
```

---

## 52. Bước đã triển khai: Dashboard Month/Year Filter

### Trạng thái

- Dashboard đã bỏ hardcode tháng/năm.
- Dashboard đã có bộ chọn tháng/năm.
- Dashboard load dữ liệu report, transaction và budget theo kỳ báo cáo được chọn.
- UI bộ lọc tháng/năm responsive trên Web và Android.

---

## 53. Bước đã triển khai: Budget Screen Month/Year Filter

### Trạng thái

- Budget Screen đã bỏ hardcode tháng/năm.
- Budget Screen đã có card kỳ ngân sách.
- Budget Screen đã có dialog chọn tháng/năm.
- Khi tạo/sửa/xóa budget, app dùng đúng tháng/năm đang chọn.

---

## 54. Bước đã triển khai: Transaction Screen Month/Year Filter

### Trạng thái

- Transaction Screen đã có bộ chọn tháng/năm.
- Transaction Screen lọc giao dịch theo tháng/năm ở phía Flutter.
- Search theo mô tả/category vẫn hoạt động.
- Filter ALL / EXPENSE / INCOME vẫn hoạt động.
- AI gợi ý category vẫn hoạt động.

---

## 55. Bước đã hoàn thành: Dashboard Charts bằng fl_chart

### Trạng thái

- Dashboard đã có biểu đồ cột (Income vs Expense, Top 5 Categories).
- Dashboard đã có biểu đồ tròn (Pie chart) hiển thị phân bổ chi tiêu theo danh mục.
- Dashboard đã có thẻ "Xu hướng tháng này" với chỉ số ↑/↓ so sánh với tháng trước.
- UI responsive trên Web (≥800px) và Mobile (<800px).

### Tính năng thêm

**Pie Chart - Phân bổ chi tiêu:**

- Hiển thị tỷ lệ phần trăm chi tiêu của từng danh mục
- Color-coded cho dễ phân biệt
- Legend dưới biểu đồ
- Chỉ hiển thị EXPENSE categories (chi tiêu)

**Trend Indicator - Xu hướng:**

- So sánh Thu nhập, Chi tiêu, Số dư với tháng trước
- Hiển thị mũi tên ↑ (tăng) hoặc ↓ (giảm)
- Phần trăm thay đổi màu đỏ (tăng) hoặc xanh (giảm)
- Tích hợp vào dashboard card

### Responsive Layout

- **Web (≥900px):** Hiển thị 2 hàng: (Bar charts side-by-side), (Pie chart + Trend side-by-side)
- **Mobile (<900px):** Hiển thị 4 cards stack theo chiều dọc

### Testing

✅ Charts hiển thị đúng dữ liệu từ API  
✅ Responsive layout hoạt động trên web và mobile  
✅ Pie chart chỉ hiển thị expense categories  
✅ Trend indicator tính toán phần trăm chính xác  
✅ Không có layout shifts hoặc overflow

---

## 56. Bước tiếp theo: CSV/PDF Export Reports

### Mục tiêu

Thêm chức năng xuất báo cáo tháng theo định dạng CSV hoặc PDF.

### Tính năng dự kiến

**Backend:**

- Thêm `ExportController.java` với endpoints export
- Thêm `ExportService.java` để generate CSV/PDF
- Sử dụng OpenCSV và Apache PDFBox

**Frontend:**

- Thêm nút "Xuất báo cáo" trong Dashboard
- Thêm `report_export_screen.dart` để chọn format export
- Download file tự động

### API Endpoints

```
GET /api/reports/export/transactions?format=csv&year=2026&month=05
GET /api/reports/export/summary?format=pdf&year=2026&month=05
```

---
