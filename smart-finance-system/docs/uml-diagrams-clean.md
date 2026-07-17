# Smart Finance System — So do UML

> Tong cong **30 so do**: 10 Use Case, 10 Activity, 10 Sequence — moi chu de co du 3 loai.

---

## 1. ĐĂNG NHẬP & XÁC THỰC

### 1.1 Use Case — Đăng nhập

`mermaid
graph TD
    subgraph "Hệ thống Xác thực"
        UC1(Đăng ký tài khoản)
        UC2(Đăng nhập)
        UC3(Đổi mật khẩu)
        UC4(Đăng xuất)
        UC5(Quên mật khẩu)
    end

    User((Người dùng)) --> UC1
    User --> UC2
    User --> UC3
    User --> UC4
    User --> UC5

    UC1 ..> UC2 : \"<<include>>\"
`

### 1.2 Activity — Đăng nhập

`mermaid
graph TD
    A([Bắt đầu]) --> B[Nhập email + password]
    B --> C[Gửi POST /api/auth/login]
    C --> D{Hợp lệ?}
    D -->|Email không tồn tại| E[Hiển thị: Email chưa đăng ký]
    E --> B
    D -->|Sai mật khẩu| F[Hiển thị: Mật khẩu không đúng]
    F --> B
    D -->|Đúng| G[Sinh JWT token]
    G --> H[Lưu token vào localStorage]
    H --> I[Lưu thông tin user]
    I --> J[Chuyển đến Dashboard]
    J --> K([Kết thúc])
`

### 1.3 Sequence — Đăng nhập

`mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant DB as PostgreSQL

    User->>App: Nhập email & password
    App->>App: Validate định dạng email
    alt Email sai định dạng
        App-->>User: "Email không hợp lệ"
    else OK
        App->>BE: POST /api/auth/login {email, password}
        BE->>DB: SELECT * FROM users WHERE email = ?
        DB-->>BE: User record (hoặc null)

        alt User không tồn tại
            BE-->>App: 401 {message: "Email chưa được đăng ký"}
            App-->>User: Hiển thị lỗi
        else Sai mật khẩu
            BE->>BE: BCrypt.verify(password, hash)
            BE-->>App: 401 {message: "Mật khẩu không đúng"}
            App-->>User: Hiển thị lỗi
        else Đúng
            BE->>BE: Generate JWT (24h expiry)
            BE-->>App: 200 {accessToken, fullName, email, userId}
            App->>App: Lưu token vào TokenStorage
            App->>App: Lưu user info vào Provider
            App-->>User: Chuyển đến Dashboard
        end
    end
`

## 2. TẠO GIAO DỊCH MỚI

### 2.1 Use Case — Tạo giao dịch

`mermaid
graph TD
    subgraph "Quản lý giao dịch"
        TC1(Tạo giao dịch thủ công)
        TC2(Phân loại bằng AI)
        TC3(Chọn danh mục thủ công)
        TC4(Chọn tài khoản ngân hàng)
        TC5(Chọn loại tiền tệ)
        TC6(Gửi feedback retrain AI)
    end

    User((Người dùng)) --> TC1
    TC1 ..> TC2 : \"<<extend>>\"
    TC1 ..> TC3 : \"<<extend>>\"
    TC1 ..> TC4 : \"<<extend>>\"
    TC1 ..> TC5 : \"<<extend>>\"
    TC2 ..> TC6 : \"<<extend>>\"
`

### 2.2 Activity — Tạo giao dịch

`mermaid
graph TD
    A([Mở dialog thêm giao dịch]) --> B[Nhập số tiền]
    B --> C[Nhập mô tả]
    C --> D{Chọn danh mục?}
    D -->|Để AI lo| E[Gọi POST /api/ai/classify]
    E --> F[Nhận category gợi ý]
    F --> G[Hiển thị gợi ý cho user]
    G --> H{Đồng ý?}
    H -->|Không| I[Chọn category khác]
    H -->|Có| J[Dùng category AI]
    D -->|Tự chọn| I
    I --> K[Chọn tài khoản + tiền tệ]
    J --> K
    K --> L{Đủ thông tin?}
    L -->|Thiếu| M[Hiển thị lỗi validation]
    M --> B
    L -->|Đủ| N[Gọi POST /api/transactions]
    N --> O[Lưu vào DB]
    O --> P{Category khác AI gợi ý?}
    P -->|Có| Q[Gọi POST /api/ai/retrain]
    P -->|Không| R[Reload danh sách]
    Q --> R
    R --> S([Kết thúc])
`

### 2.3 Sequence — Tạo giao dịch

`mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant AI as AI Service
    participant DB as PostgreSQL

    User->>App: Mở dialog + nhập "ăn sáng 45k"
    App->>BE: POST /api/ai/classify {description: "ăn sáng 45k"}
    BE->>AI: POST /api/classify-transaction
    AI->>AI: Keyword matching + ML model
    AI-->>BE: {predictedCategory: "Ăn uống", predictedType: "EXPENSE", confidence: 0.95}
    BE-->>App: {predictedCategory: "Ăn uống", confidence: 0.95}
    App-->>User: Gợi ý danh mục "Ăn uống" (95%)

    User->>App: Xác nhận + nhập số tiền 45000
    App->>BE: POST /api/transactions {amount: 45000, description: "ăn sáng 45k", categoryId: 1}
    BE->>DB: INSERT INTO transactions
    DB-->>BE: Transaction saved
    BE-->>App: {id: 123, amount: 45000, categoryName: "Ăn uống", ...}

    opt Category thay đổi so với AI gợi ý
        App->>BE: POST /api/ai/retrain {examples: ["{description, category, type}"]}
        BE->>AI: POST /api/retrain
        AI->>AI: Cập nhật model + lưu training data
        AI-->>BE: {status: "OK", totalSamples: 1}
        BE-->>App: OK
    end

    App-->>User: "Thêm giao dịch thành công"
`

## 3. QUẢN LÝ DANH MỤC

### 3.1 Use Case — Danh mục

`mermaid
graph TD
    subgraph "Quản lý danh mục"
        CC1(Tạo danh mục mới)
        CC2(Xem danh sách danh mục)
        CC3(Sửa danh mục)
        CC4(Xoá danh mục)
        CC5(Phân loại Thu / Chi)
    end

    User((Người dùng)) --> CC1
    User --> CC2
    User --> CC3
    User --> CC4
    CC1 ..> CC5 : \"<<include>>\"
    CC3 ..> CC5 : \"<<extend>>\"
`

### 3.2 Activity — Danh mục

`mermaid
graph TD
    A([Mở màn hình Danh mục]) --> B[Load danh sách]
    B --> C{Chọn thao tác?}
    C -->|Thêm| D[Nhập tên + chọn loại Thu/Chi]
    C -->|Sửa| E[Chọn danh mục cần sửa]
    C -->|Xoá| F[Chọn danh mục cần xoá]
    D --> G{Gọi tên?}
    G -->|Trống| H[Hiển thị lỗi]
    H --> D
    G -->|Có| I[Gọi POST /api/categories]
    I --> J[Reload danh sách]
    J --> K([Kết thúc])
    E --> L[Sửa tên/loại]
    L --> M["Gọi PUT /api/categories/{id}"]
    M --> J
    F --> N{Xác nhận?}
    N -->|Không| K
    N -->|Có| O["Gọi DELETE /api/categories/{id}"]
    O --> J
`

### 3.3 Sequence — Danh mục

`mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant DB as PostgreSQL

    User->>App: Mở màn hình Danh mục
    App->>BE: GET /api/categories
    BE->>DB: SELECT * FROM categories WHERE user_id = ?
    DB-->>BE: [{id: 1, name: "Ăn uống", type: "EXPENSE"}, ...]
    BE-->>App: List<CategoryResponse>
    App-->>User: Hiển thị danh sách

    User->>App: Bấm "Thêm" -> nhập "Xăng xe" (loại: Chi)
    App->>BE: POST /api/categories {name: "Xăng xe", type: "EXPENSE"}
    BE->>DB: INSERT INTO categories
    DB-->>BE: Saved
    BE-->>App: {id: 10, name: "Xăng xe", type: "EXPENSE"}
    App->>BE: GET /api/categories (reload)
    BE-->>App: List mới
    App-->>User: "Thêm danh mục thành công"

    User->>App: Bấm Sửa -> đổi "Xăng xe" -> "Nhiên liệu"
    App->>BE: PUT /api/categories/10 {name: "Nhiên liệu"}
    BE->>DB: UPDATE categories SET name = ?
    DB-->>BE: Updated
    BE-->>App: {id: 10, name: "Nhiên liệu", type: "EXPENSE"}
    App-->>User: "Cập nhật thành công"

    User->>App: Bấm Xoá
    App->>BE: DELETE /api/categories/10
    BE->>DB: Xoá (kiểm tra ràng buộc)
    DB-->>BE: Deleted
    BE-->>App: 200 OK
    App-->>User: "Xoá thành công"
`

## 4. QUẢN LÝ NGÂN SÁCH

### 4.1 Use Case — Ngân sách

`mermaid
graph TD
    subgraph "Quản lý ngân sách"
        BC1(Tạo ngân sách mới)
        BC2(Sửa hạn mức)
        BC3(Xoá ngân sách)
        BC4(Xem biểu đồ Budget vs Actual)
        BC5(Gợi ý ngân sách từ AI)
        BC6(Áp dụng gợi ý hàng loạt)
    end

    User((Người dùng)) --> BC1
    User --> BC2
    User --> BC3
    User --> BC4
    User --> BC5
    User --> BC6

    BC5 ..> BC6 : \"<<extend>>\"
    BC6 ..> BC1 : \"<<include>>\"
`

### 4.2 Activity — Ngân sách

`mermaid
graph TD
    A([Mở màn hình Ngân sách]) --> B[Chọn tháng/năm]
    B --> C[Load budgets + chi tiêu thực tế]
    C --> D[Hiển thị danh sách + biểu đồ]
    D --> E{Chọn thao tác?}
    E -->|Thêm| F[Nhập hạn mức + chọn danh mục]
    E -->|Sửa| G[Chọn budget -> sửa hạn mức]
    E -->|Xoá| H[Chọn budget -> xác nhận xoá]
    E -->|Gợi ý AI| I[Gọi POST /api/ai/budget-recommendations]
    I --> J[Hiển thị dialog gợi ý]
    J --> K{Áp dụng?}
    K -->|Không| L([Đóng])
    K -->|Có| M[Duyệt từng gợi ý]
    M --> N{Đã có budget?}
    N -->|Có| O["PUT /api/budgets/{id}"]
    N -->|Chưa| P[POST /api/budgets]
    O --> Q[Còn gợi ý?]
    P --> Q
    Q -->|Có| M
    Q -->|Không| R[Reload]
    R --> S([Kết thúc])
    F --> T[Gọi POST /api/budgets]
    T --> R
    G --> U["Gọi PUT /api/budgets/{id}"]
    U --> R
    H --> V["Gọi DELETE /api/budgets/{id}"]
    V --> R
`

### 4.3 Sequence — Ngân sách

`mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant AI as AI Service
    participant DB as PostgreSQL

    User->>App: Chọn tháng 5/2026
    App->>BE: GET /api/budgets?year=2026&month=5
    BE->>DB: SELECT * FROM budgets WHERE year=2026 AND month=5
    DB-->>BE: [{categoryId: 1, limitAmount: 3000000, spentAmount: 2500000}, ...]
    BE-->>App: List<BudgetResponse>
    App-->>User: Hiển thị budgets + % đã dùng

    User->>App: Bấm "Gợi ý AI"
    App->>BE: POST /api/ai/budget-recommendations {totalIncome, categories}
    BE->>AI: POST /api/budget-recommendations
    AI->>AI: Tính toán phân bổ 70% income
    AI-->>BE: [{categoryName: "Ăn uống", suggestedLimit: 3000000, reason: "..."}, ...]
    BE-->>App: List recommendations
    App-->>User: Dialog gợi ý

    User->>App: Bấm "Áp dụng tất cả"
    loop Mỗi gợi ý
        App->>BE: POST /api/budgets {categoryId, limitAmount, year, month}
        BE->>DB: INSERT INTO budgets
        DB-->>BE: Budget created
    end
    BE-->>App: OK
    App-->>User: "Đã áp dụng N gợi ý ngân sách"
`

## 5. GIAO DỊCH ĐỊNH KỲ

### 5.1 Use Case — Định kỳ

`mermaid
graph TD
    subgraph "Giao dịch định kỳ"
        RC1(Tạo lịch định kỳ)
        RC2(Sửa lịch định kỳ)
        RC3(Xoá lịch định kỳ)
        RC4(Bật / Tắt định kỳ)
        RC5(Xử lý thủ công ngay)
        RC6(Xem lịch sắp tới)
    end

    User((Người dùng)) --> RC1
    User --> RC2
    User --> RC3
    User --> RC4
    User --> RC5

    RC5 ..> RC1 : \"<<include>>\"
    RC1 ..> RC6 : \"<<extend>>\"
`

### 5.2 Activity — Định kỳ

`mermaid
graph TD
    A([Mở màn hình Định kỳ]) --> B[Load danh sách]
    B --> C{Chọn thao tác?}
    C -->|Thêm| D[Nhập số tiền + tần suất + ngày bắt đầu]
    C -->|Sửa| E[Chọn -> sửa thông tin]
    C -->|Bật/Tắt| F[Toggle isActive]
    C -->|Xoá| G[Xác nhận xoá]
    C -->|Xử lý ngay| H[Gọi POST .../process-now]
    D --> I{Đủ thông tin?}
    I -->|Thiếu| J[Hiển thị lỗi]
    J --> D
    I -->|Đủ| K[Gọi POST /api/recurring-transactions]
    K --> L[Reload]
    L --> M([Kết thúc])
    E --> N[Hiển thị dialog edit]
    N --> O["Gọi PUT /api/recurring-transactions/{id}"]
    O --> L
    F --> P[Gọi PATCH .../{id}/toggle]
    P --> B
    G --> Q["Gọi DELETE /api/recurring-transactions/{id}"]
    Q --> L
    H --> R[Nhận kết quả số lượng đã xử lý]
    R --> S[Hiển thị snackbar]
    S --> L
`

### 5.3 Sequence — Định kỳ

`mermaid
sequenceDiagram
    participant Cron as Scheduler (6h)
    participant App as Flutter App
    participant User as Người dùng
    participant BE as Backend API
    participant DB as PostgreSQL

    Note over Cron,DB: === LUỒNG TỰ ĐỘNG (Scheduler) ===
    Cron->>BE: POST /api/recurring-transactions/process-now
    BE->>DB: SELECT * FROM recurring_transactions WHERE is_active = true
    DB-->>BE: [Recurring A, B, C]
    loop Duyệt từng cái
        BE->>BE: nextDate <= today?
        alt Đến hạn
            BE->>DB: INSERT INTO transactions (amount, description, categoryId, userId, date=today)
            BE->>DB: UPDATE recurring_transactions SET nextDate = nextDate + frequency
            alt Hết hạn (endDate)
                BE->>DB: UPDATE SET is_active = false
            end
        end
    end
    BE-->>Cron: {processed: 3}

    Note over Cron,DB: === LUỒNG THỦ CÔNG (User) ===
    User->>App: Bấm "Xử lý ngay"
    App->>BE: POST /api/recurring-transactions/process-now
    BE->>DB: Tương tự scheduler
    DB-->>BE: Processed count
    BE-->>App: {processed: 2}
    App-->>User: "Đã xử lý 2 giao dịch định kỳ"

    Note over User,DB: === LUỒNG TẠO MỚI ===
    User->>App: Nhập thông tin định kỳ
    App->>BE: POST /api/recurring-transactions {amount, frequency, nextDate, categoryId}
    BE->>DB: INSERT INTO recurring_transactions
    DB-->>BE: Saved
    BE-->>App: {id, amount, frequency, nextDate, ...}
    App-->>User: "Tạo định kỳ thành công"
`

## 6. DASHBOARD & BÁO CÁO

### 6.1 Use Case — Dashboard

`mermaid
graph TD
    subgraph "Dashboard & Báo cáo"
        D1(Xem tổng quan thu/chi/số dư)
        D2(Xem biểu đồ tròn danh mục)
        D3(Xem biểu đồ xu hướng 6 tháng)
        D4(Xem heatmap chi tiêu theo ngày)
        D5(Xem giao dịch gần đây)
        D6(Xem cảnh báo ngân sách)
        D7(Xem phân tích AI Insights)
        D8(Xem dự đoán chi tiêu AI)
        D9(Chọn kỳ báo cáo)
    end

    User((Người dùng)) --> D1
    User --> D2
    User --> D3
    User --> D4
    User --> D5
    User --> D6
    User --> D7
    User --> D8
    User --> D9

    D2 ..> D5 : \"<<extend>>\" (tap -> lọc)
    D7 ..> D8 : \"<<extend>>\"
    D9 ..> D1 : \"<<include>>\"
`

### 6.2 Activity — Dashboard

`mermaid
graph TD
    A([Vào Dashboard]) --> B[Gọi song song 6 API]
    B --> C1[GET /api/reports/dashboard]
    B --> C2[GET /api/reports/categories]
    B --> C3[GET /api/reports/trends]
    B --> C4[POST /api/ai/spending-insights]
    B --> C5[GET /api/reports/daily-spending]
    B --> C6[GET /api/transactions/paged]
    C1 --> D1[Summary Cards: Thu/Chi/Dư/Giao dịch]
    C2 --> D2[Pie Chart + Danh sách danh mục]
    C3 --> D3[Trend Line Chart 6 tháng]
    C4 --> D4[AI Insights Cards]
    C5 --> D5[Calendar Heatmap]
    C6 --> D6[5 giao dịch gần nhất]
    D1 --> E{User tap?}
    E -->|Pie Chart| F[Chuyển đến Transactions với filter category]
    E -->|Category| F
    E -->|Giao dịch| G[Chuyển đến Transaction Screen]
    E -->|Không| E
    F --> H([Kết thúc])
    G --> H
`

### 6.3 Sequence — Dashboard

`mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant AI as AI Service
    participant DB as PostgreSQL

    User->>App: Vào Dashboard (tháng 5/2026)

    par Gọi song song 6 API
        App->>BE: GET /api/reports/dashboard?year=2026&month=5
        BE->>DB: SELECT SUM, COUNT...
        DB-->>BE: {totalIncome, totalExpense, balance, totalTransactions}
        BE-->>App: DashboardSummary

        App->>BE: GET /api/reports/categories?year=2026&month=5
        BE->>DB: GROUP BY category
        DB-->>BE: ["{categoryName, totalAmount, type}"]
        BE-->>App: List<CategoryStatistic>

        App->>BE: GET /api/reports/trends?year=2026&month=5
        BE->>DB: Lấy 6 tháng
        DB-->>BE: Monthly totals
        BE-->>App: {monthlyLabels, monthlyExpenses}

        App->>BE: POST /api/ai/spending-insights {totalIncome, totalExpense, categories}
        BE->>AI: POST /api/spending-insights
        AI->>AI: Phân tích overspend/spike/savings
        AI-->>BE: ["{type, title, description, severity}"]
        BE-->>App: List<SpendingInsight>

        App->>BE: GET /api/reports/daily-spending?year=2026&month=5
        BE->>DB: GROUP BY date
        DB-->>BE: ["{date, amount}"]
        BE-->>App: List<DailySpending>

        App->>BE: GET /api/transactions/paged?page=0&size=5
        BE->>DB: SELECT LIMIT 5
        DB-->>BE: [Transaction, ...]
        BE-->>App: PagedResponse
    end

    App->>App: isLoading = false, notifyListeners()
    App-->>User: Dashboard đầy đủ (12 widgets)

    User->>App: Tap vào Pie Chart (Ăn uống)
    App-->>User: Chuyển đến Transactions với filter "Ăn uống"
`

## 7. AI CHATBOT

### 7.1 Use Case — Chatbot

`mermaid
graph TD
    subgraph "AI Chatbot"
        CH1(Gửi câu hỏi tài chính)
        CH2(Xem gợi ý tiết kiệm)
        CH3(Hỏi về tính năng)
        CH4(Hỏi về chi tiêu tháng)
        CH5(Dự đoán tài chính)
        CH6(Xoá lịch sử chat)
    end

    User((Người dùng)) --> CH1
    User --> CH2
    User --> CH3
    User --> CH4
    User --> CH5
    User --> CH6

    CH4 ..> CH1 : \"<<extend>>\"
    CH5 ..> CH1 : \"<<extend>>\"
`

### 7.2 Activity — Chatbot

`mermaid
graph TD
    A([Mở Chatbot]) --> B[Hiển thị welcome message + quick-reply chips]
    B --> C{User chọn?}
    C -->|Gõ câu hỏi| D[Nhập text]
    C -->|Chọn chip nhanh| E[Lấy text từ chip]
    D --> F[Lưu message user vào history]
    E --> F
    F --> G[Gọi POST /api/ai/chat]
    G --> H[Backend lấy context tài chính]
    H --> I[Backend gửi lên AI Service]
    I --> J{AI trả lời?}
    J -->|Gemini| K[Nhận reply từ Gemini]
    J -->|Rule-based| L[Nhận reply từ rule matching]
    K --> M[Lưu reply vào history]
    L --> M
    M --> N[Hiển thị message AI + chips]
    N --> O{Còn hỏi tiếp?}
    O -->|Có| C
    O -->|Không| P([Kết thúc])
`

### 7.3 Sequence — Chatbot

`mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant Ctx as SpendingContextService
    participant AI as AI Service

    User->>App: Mở Chatbot
    App->>App: addWelcomeMessage()
    App-->>User: "Chào bạn!..." + quick-reply chips

    User->>App: Tap chip "Chi tiêu tháng này"
    App->>App: Lưu message vào history list
    App->>BE: POST /api/ai/chat {message: "Chi tiêu tháng này?", context: "..."}

    BE->>Ctx: buildContext(userEmail)
    Ctx->>Ctx: Query DB: tổng thu, chi, balance, budget warnings,...
    Ctx-->>BE: "Thu nhập: 15,000,000₫ | Chi tiêu: 9,500,000₫ |..."

    BE->>BE: Gộp context vào request
    BE->>AI: POST /api/chat {message, context}

    alt Gemini có key
        AI->>AI: Gemini 2.0 Flash generate
        AI-->>BE: {reply: "Tháng này bạn đã chi 9.5tr...", confidence: 0.99}
    else Fallback rule
        AI->>AI: Match pattern "chi tiêu tháng này"
        AI-->>BE: {reply: "Bạn có thể xem trên Dashboard...", confidence: 0.75}
    end

    BE-->>App: {reply, confidence}
    App->>App: Thêm reply vào history
    App-->>User: Hiển thị câu trả lời + chips gợi ý tiếp
`

## 8. TÀI KHOẢN NGÂN HÀNG

### 8.1 Use Case — Tài khoản ngân hàng

`mermaid
graph TD
    subgraph "Tài khoản ngân hàng"
        BA1(Tạo tài khoản mới)
        BA2(Xem danh sách tài khoản)
        BA3(Sửa thông tin tài khoản)
        BA4(Xoá tài khoản)
        BA5(Đặt làm mặc định)
        BA6(Cập nhật số dư)
    end

    User((Người dùng)) --> BA1
    User --> BA2
    User --> BA3
    User --> BA4
    User --> BA5
    User --> BA6
`

### 8.2 Activity — Tài khoản ngân hàng

`mermaid
graph TD
    A([Mở màn hình Tài khoản NH]) --> B[Load danh sách]
    B --> C{Chọn thao tác?}
    C -->|Thêm| D[Nhập tên + số tài khoản + ngân hàng + số dư]
    C -->|Sửa| E[Chọn tài khoản -> sửa]
    C -->|Xoá| F[Chọn -> xác nhận]
    C -->|Mặc định| G[Chọn -> set default]
    D --> H{Đủ thông tin?}
    H -->|Thiếu| I[Lỗi validation]
    I --> D
    H -->|Đủ| J[Gọi POST /api/bank-accounts]
    J --> K[Reload danh sách]
    K --> L([Kết thúc])
    E --> M["Gọi PUT /api/bank-accounts/{id}"]
    M --> K
    F --> N["Gọi DELETE /api/bank-accounts/{id}"]
    N --> K
    G --> O[Gọi PUT /api/bank-accounts/{id}/set-default]
    O --> K
`

### 8.3 Sequence — Tài khoản ngân hàng

`mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant DB as PostgreSQL

    User->>App: Mở màn hình Tài khoản NH
    App->>BE: GET /api/bank-accounts
    BE->>DB: SELECT * FROM bank_accounts WHERE user_id = ?
    DB-->>BE: ["{id, accountName, accountNumber, bankName, balance, isDefault}"]
    BE-->>App: List<BankAccountResponse>
    App-->>User: Hiển thị danh sách

    User->>App: Bấm Thêm -> nhập "VCB - Tiền lương"
    App->>BE: POST /api/bank-accounts {accountName, accountNumber, bankName, balance}
    BE->>DB: INSERT INTO bank_accounts
    DB-->>BE: Saved
    BE-->>App: {id: 5, ...}
    App-->>User: "Thêm tài khoản thành công"

    User->>App: Bấm Sửa -> đổi số dư
    App->>BE: PUT /api/bank-accounts/5 {balance: 15000000}
    BE->>DB: UPDATE bank_accounts
    DB-->>BE: Updated
    BE-->>App: {balance: 15000000}
    App-->>User: "Cập nhật thành công"
`

## 9. KẾT NỐI & ĐỒNG BỘ NGÂN HÀNG

### 9.1 Use Case — Kết nối ngân hàng

`mermaid
graph TD
    subgraph "Kết nối ngân hàng"
        BK1(Kết nối tài khoản ngân hàng mới)
        BK2(Xem danh sách kết nối)
        BK3(Ngắt kết nối)
        BK4(Đồng bộ giao dịch thủ công)
        BK5(Xem lịch sử đồng bộ)
    end

    User((Người dùng)) --> BK1
    User --> BK2
    User --> BK3
    User --> BK4
    BK4 ..> BK5 : \"<<extend>>\"
`

### 9.2 Activity — Kết nối ngân hàng

`mermaid
graph TD
    A([Mở màn hình Kết nối NH]) --> B[Load danh sách kết nối]
    B --> C{Chọn thao tác?}
    C -->|Kết nối mới| D[Chọn ngân hàng: VCB/TCB/ACB/MB/VIB/TPBank]
    D --> E[Nhập số tài khoản]
    E --> F[Xác thực (simulated)]
    F --> G{Kết nối thành công?}
    G -->|Không| H[Hiển thị lỗi]
    H --> D
    G -->|Có| I[Lưu kết nối vào DB]
    I --> J[Reload danh sách]
    J --> K([Kết thúc])
    C -->|Đồng bộ| L[Chọn kết nối]
    L --> M[Gọi POST .../{id}/sync]
    M --> N[Nhận kết quả sync]
    N --> O[Hiển thị số giao dịch mới]
    O --> J
    C -->|Ngắt kết nối| P[Chọn -> xác nhận]
    P --> Q["Gọi DELETE /api/bank-connections/{id}"]
    Q --> J
`

### 9.3 Sequence — Kết nối ngân hàng

`mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant BankAPI as Bank Simulator
    participant DB as PostgreSQL

    User->>App: Chọn ngân hàng VCB + nhập số tài khoản
    App->>BE: POST /api/bank-connections {bankCode: "VCB", accountNumber}
    BE->>DB: INSERT INTO bank_connections
    DB-->>BE: {id, bankCode: "VCB", connected: true}
    BE-->>App: {id, bankName: "Vietcombank", connected: true}
    App-->>User: "Kết nối Vietcombank thành công"

    User->>App: Bấm "Đồng bộ"
    App->>BE: POST /api/bank-connections/1/sync
    BE->>BankAPI: GET /api/vcb/transactions (simulated)
    BankAPI-->>BE: [{date, amount, description}, ...]

    loop Mỗi giao dịch từ bank
        BE->>DB: INSERT INTO transactions (bankAccountId, amount, description, date)
        DB-->>BE: Created
    end

    BE->>DB: UPDATE bank_connections SET last_sync = NOW()
    DB-->>BE: Updated
    BE-->>App: {synced: 15, newTransactions: 15}
    App-->>User: "Đồng bộ thành công! 15 giao dịch mới"
`

## 10. SAO LƯU & PHỤC HỒI

### 10.1 Use Case — Sao lưu

`mermaid
graph TD
    subgraph "Sao lưu & Phục hồi"
        EXP1(Xuất dữ liệu JSON)
        EXP2(Nhập dữ liệu JSON)
        EXP3(Xem dung lượng dữ liệu)
        EXP4(Tải file JSON xuống)
        EXP5(Chọn file JSON để import)
    end

    User((Người dùng)) --> EXP1
    User --> EXP2
    User --> EXP3
    EXP1 ..> EXP4 : \"<<include>>\"
    EXP2 ..> EXP5 : \"<<include>>\"
`

### 10.2 Activity — Sao lưu

`mermaid
graph TD
    A([Mở màn hình Sao lưu]) --> B{Chọn thao tác?}
    B -->|Xuất dữ liệu| C[Gọi GET /api/backup/export]
    C --> D[Nhận JSON từ backend]
    D --> E[Tạo blob + download file]
    E --> F([Kết thúc])
    B -->|Nhập dữ liệu| G[Chọn file JSON từ máy]
    G --> H{File hợp lệ?}
    H -->|Sai định dạng| I[Hiển thị lỗi]
    I --> G
    H -->|Đúng| J[Xem preview: số records]
    J --> K{Xác nhận import?}
    K -->|Không| F
    K -->|Có| L[Gọi POST /api/backup/import]
    L --> M[Nhận kết quả]
    M --> N[Hiển thị: Đã import thành công N records]
    N --> F
`

### 10.3 Sequence — Sao lưu

`mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant DB as PostgreSQL

    Note over User,DB: === LUỒNG XUẤT DỮ LIỆU ===
    User->>App: Bấm "Xuất dữ liệu"
    App->>BE: GET /api/backup/export
    BE->>DB: SELECT * FROM transactions WHERE user_id = ?
    BE->>DB: SELECT * FROM categories WHERE user_id = ?
    BE->>DB: SELECT * FROM budgets WHERE user_id = ?
    BE->>DB: SELECT * FROM bank_accounts WHERE user_id = ?
    BE->>DB: SELECT * FROM recurring_transactions WHERE user_id = ?
    DB-->>BE: Tất cả dữ liệu user
    BE->>BE: Đóng gói thành JSON {transactions, categories, budgets, bankAccounts, recurringTransactions}
    BE-->>App: JSON stream
    App->>App: Tạo file blob
    App-->>User: Download file smart_finance_backup.json

    Note over User,DB: === LUỒNG NHẬP DỮ LIỆU ===
    User->>App: Chọn file JSON từ máy
    App->>App: Parse JSON + hiển thị preview
    App-->>User: "Sẽ import: 50 transactions, 8 categories, 3 budgets..."
    User->>App: Xác nhận Import
    App->>BE: POST /api/backup/import {data: JSON}
    BE->>DB: DELETE existing data (tuỳ chọn)
    BE->>DB: INSERT từng record
    DB-->>BE: Imported
    BE-->>App: {imported: {transactions: 50, categories: 8, budgets: 3}}
    App-->>User: "Import thành công! 50 giao dịch, 8 danh mục, 3 ngân sách"
`

## Tổng kết

