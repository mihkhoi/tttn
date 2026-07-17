# Smart Finance System

Hệ thống quản lý tài chính thông minh 3 tầng: **Flutter** (Mobile/Web) — **Spring Boot** (Backend REST API) — **FastAPI** (AI Service).

> **Tổng quan:** 8 entities + Role enum — 16 controllers — 68 API endpoints + 7 AI endpoints — 13 Flutter feature modules — Admin Panel — **0 lỗi (analyze/compile)** — **36 Java tests + 67 AI tests pass** — **36 UML diagrams**

---

## Cấu trúc thư mục

```
smart-finance-system/
├── ai_service/                           # Python FastAPI (AI Service) — port 5000
│   └── app/
│       ├── main.py                       # FastAPI entry point
│       ├── api/routes.py                 # 6 AI routes + health
│       ├── models/classifier.py          # scikit-learn pipeline (188 samples, 9 categories)
│       └── services/
│           ├── chat_service.py           # Rule-based (12 patterns) + OpenRouter chatbot
│           ├── classification_service.py # Keyword → ML (RandomForest) → fallback
│           ├── insight_service.py        # Overspend/spike/savings-rate analysis
│           ├── budget_service.py         # Priority allocation (Nhà ở 30%, Ăn uống 20%, ...)
│           └── prediction_service.py     # Linear regression + R² + trend analysis
│
├── backend/                              # Java Spring Boot 4.0.6 — port 8081
│   └── src/main/java/smartfinance/
│       ├── SmartfinanceApplication.java  # @SpringBootApplication
│       ├── controller/                   # 16 controllers
│       ├── service/impl/                 # Service implementations
│       ├── entity/                       # 8 entities + Role enum (USER/ADMIN)
│       ├── repository/                   # JPA Repositories + custom queries
│       ├── dto/request/                  # 12 request DTOs
│       ├── dto/response/                 # 14 response DTOs
│       ├── security/                     # JWT filter, SecurityConfig, JwtService
│       ├── scheduler/                    # RecurringTransactionScheduler (cron 6h sáng)
│       └── config/                       # AiServiceConfig, JwtConfig, RestClientConfig
│
├── mobile_web_app/                       # Flutter (Mobile + Web)
│   └── lib/
│       ├── main.dart                     # MultiProvider (13 providers) + MaterialApp + Theme
│       ├── core/
│       │   ├── network/api_client.dart   # Dio + JWT interceptors
│       │   └── storage/token_storage.dart # SharedPreferences
│       ├── features/                     # 13 feature modules
│       │   ├── auth/                     # Login, Register
│       │   ├── dashboard/                # Summary cards, pie/bar/line charts, heatmap, AI insights
│       │   ├── transactions/             # CRUD + search/filter/sort + AI classify button
│       │   ├── categories/               # CRUD INCOME/EXPENSE
│       │   ├── budgets/                  # Budget vs actual, progress bars, AI recommendations
│       │   ├── chatbot/                  # Chat UI với AI assistant
│       │   ├── recurring/                # CRUD + toggle active + process now
│       │   ├── bank_accounts/            # CRUD + balance
│       │   ├── bank_integration/         # Connect 6 Vietnamese banks (simulated)
│       │   ├── notifications/            # List + unread badge + mark read
│       │   ├── backup/                   # Export/Import JSON
│       │   ├── admin/                    # Admin Panel (users, stats)
│       │   ├── onboarding/               # 3-page intro carousel
│       │   └── profile/                  # Edit name, change password, logout
│       └── shared/
│           ├── providers/theme_provider.dart
│           ├── themes/app_theme.dart     # Light + Dark theme
│           ├── widgets/app_shell.dart    # Bottom nav (5 tabs) + sidebar
│           └── utils/                    # Backup export helper (web/io)
```

---

## Tính năng chi tiết

| # | Module | Backend Controller | Flutter Screen | AI tích hợp |
|---|--------|-------------------|----------------|-------------|
| 1 | **Auth** | `AuthController` (2 endpoints) | `login_screen`, `register_screen` | — |
| 2 | **Dashboard** | `ReportController` (4 endpoints) | `dashboard_screen` + widgets | Phân tích chi tiêu, dự đoán |
| 3 | **Giao dịch** | `TransactionController` (7 endpoints) | `transaction_screen` | Phân loại tự động |
| 4 | **Danh mục** | `CategoryController` (5 endpoints) | `category_screen` | — |
| 5 | **Ngân sách** | `BudgetController` (5 endpoints) | `budget_screen` | Đề xuất ngân sách |
| 6 | **AI Chat** | `AiController` (6 endpoints) | `chatbot_screen` | OpenRouter + context tài chính |
| 7 | **Định kỳ** | `RecurringTransactionController` (7 endpoints) | `recurring_screen` | — |
| 8 | **Tài khoản NH** | `BankAccountController` (5 endpoints) | `bank_account_screen` | — |
| 9 | **Bank Integration** | `BankConnectionController` (5 endpoints) | `bank_integration_screen` | — |
| 10 | **Thông báo** | `NotificationController` (6 endpoints) | `notification_screen` | — |
| 11 | **Sao lưu** | `BackupController` (2 endpoints) | `backup_screen` | — |
| 12 | **Profile** | `UserController` (3 endpoints) | `profile_screen` | — |
| 13 | **Admin** | `AdminController` (5 endpoints) | `admin_screen` | — |
| — | **SePay** | `SePayConfigController` + `SePayWebhookController` (5 endpoints) | — | — |

---

## API Endpoints

### Auth — `/api/auth`
| Method | Path | Mô tả |
|--------|------|-------|
| POST | `/api/auth/register` | Đăng ký → JWT |
| POST | `/api/auth/login` | Đăng nhập → JWT |

### User — `/api/users`
| Method | Path | Mô tả |
|--------|------|-------|
| GET | `/api/users/me` | Xem profile |
| PUT | `/api/users/me` | Sửa tên |
| PUT | `/api/auth/change-password` | Đổi mật khẩu |

### Transactions — `/api/transactions`
| Method | Path | Mô tả |
|--------|------|-------|
| GET | `/api/transactions` | Danh sách giao dịch |
| GET | `/api/transactions/paged` | Danh sách phân trang |
| POST | `/api/transactions` | Tạo mới (categoryId optional → auto-classify) |
| GET | `/api/transactions/{id}` | Chi tiết |
| PUT | `/api/transactions/{id}` | Cập nhật |
| DELETE | `/api/transactions/{id}` | Xoá |
| DELETE | `/api/transactions/bulk` | Xoá nhiều |

### Categories — `/api/categories`
Full CRUD: GET, POST, GET/{id}, PUT/{id}, DELETE/{id}

### Budgets — `/api/budgets`
Full CRUD + query params `year`, `month`

### Recurring — `/api/recurring-transactions`
Full CRUD + PATCH toggle + POST process-now

### Bank Accounts — `/api/bank-accounts`
Full CRUD

### Bank Connections — `/api/bank-connections`
GET, POST, GET/{id}, DELETE/{id}, POST/{id}/sync

### Notifications — `/api/notifications`
GET, GET/unread, GET/unread-count, PUT/{id}/read, PUT/read-all, POST/test

### SePay — `/api/sepay` & `/api/webhooks/sepay`
POST/GET/DELETE config, POST sync, POST webhook

### Reports — `/api/reports`
| Method | Path | Mô tả |
|--------|------|-------|
| GET | `/api/reports/dashboard` | Tổng quan (income, expense, balance) |
| GET | `/api/reports/categories` | Thống kê theo danh mục |
| GET | `/api/reports/trends` | Phân tích xu hướng |
| GET | `/api/reports/daily-spending` | Chi tiêu theo ngày |

### AI — `/api/ai`
| Method | Path | Mô tả |
|--------|------|-------|
| POST | `/api/ai/classify` | Phân loại giao dịch |
| POST | `/api/ai/chat` | Chat với AI |
| POST | `/api/ai/spending-insights` | Phân tích chi tiêu |
| POST | `/api/ai/budget-recommendations` | Đề xuất ngân sách |
| POST | `/api/ai/predict-spending` | Dự đoán chi tiêu |
| POST | `/api/ai/retrain` | Huấn luyện lại mô hình |

### Backup — `/api/backup`
| Method | Path | Mô tả |
|--------|------|-------|
| GET | `/api/backup/export` | Export JSON toàn bộ dữ liệu |
| POST | `/api/backup/import` | Import JSON |

### Admin — `/api/admin`
| Method | Path | Mô tả | Quyền |
|--------|------|-------|-------|
| GET | `/api/admin/users` | Danh sách tất cả user | ADMIN |
| GET | `/api/admin/users/{id}` | Chi tiết user | ADMIN |
| PUT | `/api/admin/users/{id}/role` | Nâng/hạ quyền user | ADMIN |
| DELETE | `/api/admin/users/{id}` | Xoá user (không xoá được admin) | ADMIN |
| GET | `/api/admin/stats` | Thống kê toàn hệ thống | ADMIN |

### Default admin account
- **Email:** `admin@smartfinance.com`
- **Password:** `admin123`
- Được tạo tự động khi chạy backend lần đầu

---

## Entity Relationships

```
User 1──N Transaction ──N Category (FK: category_id)
User 1──N Budget       ──N Category (per month)
User 1──N RecurringTransaction ──N Category
User 1──N BankAccount
User 1──N BankConnection
User 1──N Notification
```

### User — `users`
| Field | Type | Ghi chú |
|-------|------|---------|
| id | Long | PK |
| fullName | String(100) | |
| email | String(150) | unique, login |
| password | String | Bcrypt hash |
| role | Role(String) | USER (mặc định) / ADMIN |
| preferredCurrency | String(3) | Default "VND" |
| createdAt | LocalDateTime | Auto |

### Transaction — `transactions`
| Field | Type | Ghi chú |
|-------|------|---------|
| id | Long | PK |
| amount | BigDecimal | Số tiền |
| description | String | Mô tả |
| transactionDate | LocalDate | Ngày giao dịch |
| currency | String(3) | Default "VND" |
| category | Category | FK → categories |
| user | User | FK → users |
| bankAccount | BankAccount | Nullable |

### Category — `categories`
| Field | Type | Ghi chú |
|-------|------|---------|
| id | Long | PK |
| name | String(100) | VD: "Ăn uống" |
| type | CategoryType | INCOME / EXPENSE |
| user | User | FK → users |

### Budget — `budgets`
| Field | Type | Ghi chú |
|-------|------|---------|
| id | Long | PK |
| limitAmount | BigDecimal | Hạn mức |
| year, month | Integer | Kỳ |
| category | Category | FK |
| user | User | FK |

### RecurringTransaction — `recurring_transactions`
| Field | Type | Ghi chú |
|-------|------|---------|
| id | Long | PK |
| amount | BigDecimal | |
| frequency | RecurringFrequency | DAILY/WEEKLY/MONTHLY/YEARLY |
| nextDate | LocalDate | Lần tới |
| endDate | LocalDate | Nullable |
| isActive | boolean | |

### BankAccount — `bank_accounts`
| Field | Type | Ghi chú |
|-------|------|---------|
| id | Long | PK |
| accountName | String | VD: "Ví Momo" |
| accountNumber | String | Nullable |
| bankName | String | Nullable |
| balance | BigDecimal | Số dư |
| isDefault | boolean | |

### BankConnection — `bank_connections`
| Field | Type | Ghi chú |
|-------|------|---------|
| id | Long | PK |
| bankCode | String(20) | VD: "VCB" |
| bankName | String(100) | VD: "Vietcombank" |
| connected | boolean | Default true |
| lastSync | LocalDateTime | |

### Notification — `notifications`
| Field | Type | Ghi chú |
|-------|------|---------|
| id | Long | PK |
| title | String | |
| message | String | |
| type | NotificationType | BUDGET_ALERT / SUBSCRIPTION_REMINDER / GOAL_COMPLETED / SYSTEM |
| isRead | boolean | Default false |

---

## Công nghệ

### Flutter (Dart ^3.9.2)
| Package | Mục đích |
|---------|----------|
| dio | HTTP client + interceptors |
| provider | State management |
| go_router | Routing |
| shared_preferences | Local storage |
| intl | VND format + locale |
| fl_chart | PieChart, BarChart, LineChart |
| file_picker | Chọn file JSON backup |
| image_picker | Chọn ảnh |

### Spring Boot 4.0.6 (Java 25)
| Dependency | Mục đích |
|------------|----------|
| spring-boot-starter-data-jpa | Hibernate ORM |
| spring-boot-starter-security | JWT authentication |
| spring-boot-starter-validation | @Valid |
| spring-boot-starter-webmvc | REST API |
| postgresql | Database driver |
| lombok | @Getter @Setter @Builder |
| jjwt 0.12.6 | JWT generation |
| opencsv 5.8 | CSV export |
| pdfbox 2.0.29 | PDF export |

### AI Service (FastAPI)
| Package | Mục đích |
|---------|----------|
| fastapi + uvicorn | Web framework |
| google-genai | Gemini API |
| scikit-learn | RandomForest classifier |
| pandas + numpy | Data processing |
| joblib | Model persistence |
| python-dotenv | Quản lý API key |

---

## Kiểm tra lỗi

```bash
# Backend (36 tests)
cd backend
.\mvnw.cmd compile -q      # No errors
.\mvnw.cmd test             # BUILD SUCCESS

# Flutter
cd mobile_web_app
flutter analyze              # No issues found
flutter clean && flutter pub get && flutter analyze  # (nếu cache cũ)

# AI Service (67 tests)
cd ai_service
python -m pytest tests/ -v   # 67 passed
```

---

## Cài đặt & Chạy

### Yêu cầu
- JDK 25+, Maven
- Flutter 3.29+, Dart 3.9+
- Python 3.10+
- PostgreSQL 16+

### 1. Database
```sql
CREATE DATABASE smart_finance_db;
```

### 2. Backend — Spring Boot (port 8081)
```bash
cd backend
# Sửa application.properties: datasource url, username, password
.\mvnw.cmd spring-boot:run
```

### 3. AI Service — FastAPI (port 5000)
```bash
cd ai_service
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
# Tạo file .env: OPENROUTER_API_KEY=sk-or-...
python -m uvicorn app.main:app --port 5000
```

### 4. Flutter — Web/Mobile
```bash
cd mobile_web_app
flutter pub get
flutter run -d chrome        # Web
flutter run -d windows       # Desktop
flutter run                   # Mobile emulator/device
```

#### 📱 Chạy trên điện thoại thật (Real Device)
1. Bật *Tùy chọn nhà phát triển* → Bật *Gỡ lỗi USB*
2. Kết nối điện thoại với máy tính qua cáp USB
3. Đảm bảo điện thoại và máy tính dùng chung một mạng Wi-Fi
4. Tìm IP máy tính: `ipconfig` (Windows) hoặc `ifconfig` (Mac/Linux)
5. Mở `mobile_web_app/lib/core/constants/api_constants.dart`
6. Nếu Android thật qua USB: chạy `adb reverse tcp:8081 tcp:8081` (app tự dùng localhost)
7. Nếu Android/iOS thật khác mạng: cập nhật `_realDeviceHost` với IP máy tính

---

## UML Diagrams

Tổng cộng **36 sơ đồ** (12 Use Case, 12 Activity, 12 Sequence) — xem chi tiết tại [`docs/uml-diagrams.md`](docs/uml-diagrams.md).

---

## Ghi chú

- OpenRouter API key hiện tại đã hết hạn (free tier), AI service tự động fallback về rule-based
- JWT hết hạn sau 24h, tự động refresh khi gọi API
- Giao dịch định kỳ tự động tạo lúc 6h sáng mỗi ngày (cron)
- Backup export tất cả dữ liệu user (transactions, categories, budgets, recurring, bank accounts)
- Android Emulator dùng `10.0.2.2` để truy cập backend host
- Backend config `app.ai.base-url=http://localhost:8000` — cần chạy AI service ở port 5000
