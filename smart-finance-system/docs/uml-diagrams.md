# Smart Finance System — So do UML

> Tong cong **36 so do**: 12 Use Case, 12 Activity, 12 Sequence — gom 10 chu de chi tiet + 3 tong quan.

---

## 1. USE CASE DIAGRAMS

### 1.1 Use Case — Đăng nhập

```mermaid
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

    UC1 -.->|"<<include>>"| UC2
```

*Sơ đồ: 1.1 Use Case — Đăng nhập*

![1.1 Use Case — Đăng nhập](images/d1-1-usecase-ng-nh-p-x-c-th-c.png)

### 1.2 Use Case — Tạo giao dịch

```mermaid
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
    TC1 -.->|"<<extend>>"| TC2
    TC1 -.->|"<<extend>>"| TC3
    TC1 -.->|"<<extend>>"| TC4
    TC1 -.->|"<<extend>>"| TC5
    TC2 -.->|"<<extend>>"| TC6
```

*Sơ đồ: 1.2 Use Case — Tạo giao dịch*

![1.2 Use Case — Tạo giao dịch](images/d1-2-usecase-ng-nh-p-x-c-th-c.png)

### 1.3 Use Case — Danh mục

```mermaid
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
    CC1 -.->|"<<include>>"| CC5
    CC3 -.->|"<<extend>>"| CC5
```

*Sơ đồ: 1.3 Use Case — Danh mục*

![1.3 Use Case — Danh mục](images/d1-3-usecase-ng-nh-p-x-c-th-c.png)

### 1.4 Use Case — Ngân sách

```mermaid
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

    BC5 -.->|"<<extend>>"| BC6
    BC6 -.->|"<<include>>"| BC1
```

*Sơ đồ: 1.4 Use Case — Ngân sách*

![1.4 Use Case — Ngân sách](images/d1-4-usecase-ng-nh-p-x-c-th-c.png)

### 1.5 Use Case — Định kỳ

```mermaid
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

    RC5 -.->|"<<include>>"| RC1
    RC1 -.->|"<<extend>>"| RC6
```

*Sơ đồ: 1.5 Use Case — Định kỳ*

![1.5 Use Case — Định kỳ](images/d1-5-usecase-ng-nh-p-x-c-th-c.png)

### 1.6 Use Case — Dashboard

```mermaid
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

    D2 -.->|"<<extend>>"|D5
    D7 -.->|"<<extend>>"| D8
    D9 -.->|"<<include>>"| D1
```

*Sơ đồ: 1.6 Use Case — Dashboard*

![1.6 Use Case — Dashboard](images/d1-6-usecase-ng-nh-p-x-c-th-c.png)

### 1.7 Use Case — Chatbot

```mermaid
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

    CH4 -.->|"<<extend>>"| CH1
    CH5 -.->|"<<extend>>"| CH1
```

*Sơ đồ: 1.7 Use Case — Chatbot*

![1.7 Use Case — Chatbot](images/d1-7-usecase-ng-nh-p-x-c-th-c.png)

### 1.8 Use Case — Tài khoản ngân hàng

```mermaid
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
```

*Sơ đồ: 1.8 Use Case — Tài khoản ngân hàng*

![1.8 Use Case — Tài khoản ngân hàng](images/d1-8-usecase-ng-nh-p-x-c-th-c.png)

### 1.9 Use Case — Kết nối ngân hàng

```mermaid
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
    BK4 -.->|"<<extend>>"| BK5
```

*Sơ đồ: 1.9 Use Case — Kết nối ngân hàng*

![1.9 Use Case — Kết nối ngân hàng](images/d1-9-usecase-ng-nh-p-x-c-th-c.png)

### 1.10 Use Case — Sao lưu

```mermaid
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
    EXP1 -.->|"<<include>>"| EXP4
    EXP2 -.->|"<<include>>"| EXP5
```

*Sơ đồ: 1.10 Use Case — Sao lưu*

![1.10 Use Case — Sao lưu](images/d1-10-usecase-ng-nh-p-x-c-th-c.png)

### 1.11 Use Case tổng

```mermaid
graph TD
    User((Người dùng)) --> UC01(Đăng ký / Đăng nhập)
    User --> UC02(Quản lý thu chi)
    User --> UC03(Quản lý danh mục)
    User --> UC04(Quản lý ngân sách)
    User --> UC05(Quản lý định kỳ)
    User --> UC06(Xem Dashboard & Báo cáo)
    User --> UC07(Trò chuyện AI)
    User --> UC08(Quản lý tài khoản NH)
    User --> UC09(Kết nối ngân hàng)
    User --> UC10(Sao lưu & Phục hồi)

    subgraph "Xác thực"
        UC01
    end

    subgraph "Tính năng chính"
        UC02
        UC03
        UC04
        UC05
    end

    subgraph "AI & Phân tích"
        UC06
        UC07
    end

    subgraph "Ngân hàng"
        UC08
        UC09
    end

    subgraph "Hệ thống"
        UC10
    end

    UC02 -.->|"<<include>>"| UC03
    UC07 -.->|"<<extend>>"| UC06
    UC09 -.->|"<<include>>"| UC08
```

*Sơ đồ: 1.11 Use Case tổng*

![1.11 Use Case tổng](images/d1-11-usecase-tong-quan.png)
### 1.12 Use Case — Admin

```mermaid
graph TD
    subgraph "Admin Panel"
        AD1(Quản lý người dùng)
        AD2(Xem thống kê hệ thống)
        AD3(Xem chi tiết user)
        AD4(Nâng / hạ quyền user)
        AD5(Xoá người dùng)
    end

    Admin((Quản trị viên)) --> AD1
    Admin --> AD2
    Admin --> AD3
    Admin --> AD4
    Admin --> AD5

    AD1 -.->|"<<include>>"| AD3
    AD4 -.->|"<<extend>>"| AD1
    AD5 -.->|"<<extend>>"| AD1
```

*Sơ đồ: 1.12 Use Case — Admin*

![1.12 Use Case — Admin](images/d1-12-usecase-admin.png)



---

## 2. ACTIVITY DIAGRAMS

### 2.1 Activity — Đăng nhập

```mermaid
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
```

*Sơ đồ: 2.1 Activity — Đăng nhập*

![2.1 Activity — Đăng nhập](images/d2-1-activity-ng-nh-p-x-c-th-c.png)

### 2.2 Activity — Tạo giao dịch

```mermaid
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
```

*Sơ đồ: 2.2 Activity — Tạo giao dịch*

![2.2 Activity — Tạo giao dịch](images/d2-2-activity-ng-nh-p-x-c-th-c.png)

### 2.3 Activity — Danh mục

```mermaid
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
```

*Sơ đồ: 2.3 Activity — Danh mục*

![2.3 Activity — Danh mục](images/d2-3-activity-ng-nh-p-x-c-th-c.png)

### 2.4 Activity — Ngân sách

```mermaid
graph TD
    A([Mở màn hình Ngân sách]) --> B[Chọn tháng/năm]
    B --> C[Load budgets + chi tiêu thực tế]
    C --> D[Hiển thị danh sách + biểu đồ]
    D --> E{Chọn thao tác?}
    E -->|Thêm| F[Nhập hạn mức + chọn danh mục]
    E -->|Sửa| G["Chọn budget -> sửa hạn mức"]
    E -->|Xoá| H["Chọn budget -> xác nhận xoá"]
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
```

*Sơ đồ: 2.4 Activity — Ngân sách*

![2.4 Activity — Ngân sách](images/d2-4-activity-ng-nh-p-x-c-th-c.png)

### 2.5 Activity — Định kỳ

```mermaid
graph TD
    A([Mở màn hình Định kỳ]) --> B[Load danh sách]
    B --> C{Chọn thao tác?}
    C -->|Thêm| D[Nhập số tiền + tần suất + ngày bắt đầu]
    C -->|Sửa| E["Chọn -> sửa thông tin"]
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
    F --> P["Gọi PATCH .../{id}/toggle"]
    P --> B
    G --> Q["Gọi DELETE /api/recurring-transactions/{id}"]
    Q --> L
    H --> R[Nhận kết quả số lượng đã xử lý]
    R --> S[Hiển thị snackbar]
    S --> L
```

*Sơ đồ: 2.5 Activity — Định kỳ*

![2.5 Activity — Định kỳ](images/d2-5-activity-ng-nh-p-x-c-th-c.png)

### 2.6 Activity — Dashboard

```mermaid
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
```

*Sơ đồ: 2.6 Activity — Dashboard*

![2.6 Activity — Dashboard](images/d2-6-activity-ng-nh-p-x-c-th-c.png)

### 2.7 Activity — Chatbot

```mermaid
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
```

*Sơ đồ: 2.7 Activity — Chatbot*

![2.7 Activity — Chatbot](images/d2-7-activity-ng-nh-p-x-c-th-c.png)

### 2.8 Activity — Tài khoản ngân hàng

```mermaid
graph TD
    A([Mở màn hình Tài khoản NH]) --> B[Load danh sách]
    B --> C{Chọn thao tác?}
    C -->|Thêm| D[Nhập tên + số tài khoản + ngân hàng + số dư]
    C -->|Sửa| E["Chọn tài khoản -> sửa"]
    C -->|Xoá| F["Chọn -> xác nhận"]
    C -->|Mặc định| G["Chọn -> set default"]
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
    G --> O["Gọi PUT /api/bank-accounts/{id}/set-default"]
    O --> K
```

*Sơ đồ: 2.8 Activity — Tài khoản ngân hàng*

![2.8 Activity — Tài khoản ngân hàng](images/d2-8-activity-ng-nh-p-x-c-th-c.png)

### 2.9 Activity — Kết nối ngân hàng

```mermaid
graph TD
    A([Mở màn hình Kết nối NH]) --> B[Load danh sách kết nối]
    B --> C{Chọn thao tác?}
    C -->|Kết nối mới| D[Chọn ngân hàng: VCB/TCB/ACB/MB/VIB/TPBank]
    D --> E[Nhập số tài khoản]
    E --> F["Xác thực (simulated)"]
    F --> G{Kết nối thành công?}
    G -->|Không| H[Hiển thị lỗi]
    H --> D
    G -->|Có| I[Lưu kết nối vào DB]
    I --> J[Reload danh sách]
    J --> K([Kết thúc])
    C -->|Đồng bộ| L[Chọn kết nối]
    L --> M["Gọi POST .../{id}/sync"]
    M --> N[Nhận kết quả sync]
    N --> O[Hiển thị số giao dịch mới]
    O --> J
    C -->|Ngắt kết nối| P["Chọn -> xác nhận"]
    P --> Q["Gọi DELETE /api/bank-connections/{id}"]
    Q --> J
```

*Sơ đồ: 2.9 Activity — Kết nối ngân hàng*

![2.9 Activity — Kết nối ngân hàng](images/d2-9-activity-ng-nh-p-x-c-th-c.png)

### 2.10 Activity — Sao lưu

```mermaid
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
```

*Sơ đồ: 2.10 Activity — Sao lưu*

![2.10 Activity — Sao lưu](images/d2-10-activity-ng-nh-p-x-c-th-c.png)

### 2.11 Activity tổng

```mermaid
graph TD
    A([Bắt đầu]) --> B[Đăng nhập]
    B --> C{Đăng nhập thành công?}
    C -->|Thất bại| B
    C -->|Thành công| D[Dashboard tổng quan]
    D --> E{Chọn chức năng}
    E -->|Thu chi| F[Thêm / Sửa / Xoá giao dịch]
    E -->|Danh mục| G[Quản lý danh mục]
    E -->|Ngân sách| H[Đặt hạn mức + theo dõi]
    E -->|Định kỳ| I[Tạo / Sửa giao dịch định kỳ]
    E -->|AI Chat| J[Hỏi đáp tài chính]
    E -->|Báo cáo| K[Xem Dashboard + Insights]
    E -->|Ngân hàng| L[Kết nối + đồng bộ NH]
    E -->|Sao lưu| M[Xuất / Nhập dữ liệu]
    F --> N[AI phân loại tự động]
    N --> O[Kiểm tra ngân sách]
    O --> P{Cảnh báo vượt ngân sách?}
    P -->|Có| Q[Hiển thị thông báo]
    P -->|Không| R[Lưu giao dịch]
    Q --> R
    R --> K
    G --> K
    H --> K
    I --> K
    J --> K
    L --> K
    M --> S([Kết thúc])
    K --> S
```

*Sơ đồ: 2.11 Activity tổng*

![2.11 Activity tổng](images/d2-11-activity-tong-quan.png)
### 2.12 Activity — Admin

```mermaid
graph TD
    A([Đăng nhập admin]) --> B{Role = ADMIN?}
    B -->|Không| C[Chuyển đến User Dashboard]
    B -->|Có| D[Admin Dashboard]
    D --> E{Chọn chức năng}
    E -->|Xem users| F[Gọi GET /api/admin/users]
    F --> G[Hiển thị danh sách + role]
    G --> H{Thao tác}
    H -->|Nâng role| I["PUT /api/admin/users/{id}/role"]
    H -->|Xoá user| J["DELETE /api/admin/users/{id}"]
    H -->|Quay lại| E
    I --> K[Reload danh sách]
    J --> K
    K --> G
    E -->|Thống kê| L[Gọi GET /api/admin/stats]
    L --> M[Hiển thị biểu đồ + số liệu]
    M --> E
    E -->|Xem chi tiết user| N["GET /api/admin/users/{id}"]
    N --> O[Hiển thị thông tin + dữ liệu user]
    O --> E
    E -->|Đăng xuất| P([Kết thúc])
```

*Sơ đồ: 2.12 Activity — Admin*

![2.12 Activity — Admin](images/d2-12-activity-admin.png)



---

## 3. SEQUENCE DIAGRAMS

### 3.1 Sequence — Đăng nhập

```mermaid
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
```

*Sơ đồ: 3.1 Sequence — Đăng nhập*

![3.1 Sequence — Đăng nhập](images/d3-1-sequence-ng-nh-p-x-c-th-c.png)

### 3.2 Sequence — Tạo giao dịch

```mermaid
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
```

*Sơ đồ: 3.2 Sequence — Tạo giao dịch*

![3.2 Sequence — Tạo giao dịch](images/d3-2-sequence-ng-nh-p-x-c-th-c.png)

### 3.3 Sequence — Danh mục

```mermaid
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
```

*Sơ đồ: 3.3 Sequence — Danh mục*

![3.3 Sequence — Danh mục](images/d3-3-sequence-ng-nh-p-x-c-th-c.png)

### 3.4 Sequence — Ngân sách

```mermaid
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
```

*Sơ đồ: 3.4 Sequence — Ngân sách*

![3.4 Sequence — Ngân sách](images/d3-4-sequence-ng-nh-p-x-c-th-c.png)

### 3.5 Sequence — Định kỳ

```mermaid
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
```

*Sơ đồ: 3.5 Sequence — Định kỳ*

![3.5 Sequence — Định kỳ](images/d3-5-sequence-ng-nh-p-x-c-th-c.png)

### 3.6 Sequence — Dashboard

```mermaid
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
```

*Sơ đồ: 3.6 Sequence — Dashboard*

![3.6 Sequence — Dashboard](images/d3-6-sequence-ng-nh-p-x-c-th-c.png)

### 3.7 Sequence — Chatbot

```mermaid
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
```

*Sơ đồ: 3.7 Sequence — Chatbot*

![3.7 Sequence — Chatbot](images/d3-7-sequence-ng-nh-p-x-c-th-c.png)

### 3.8 Sequence — Tài khoản ngân hàng

```mermaid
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
```

*Sơ đồ: 3.8 Sequence — Tài khoản ngân hàng*

![3.8 Sequence — Tài khoản ngân hàng](images/d3-8-sequence-ng-nh-p-x-c-th-c.png)

### 3.9 Sequence — Kết nối ngân hàng

```mermaid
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
```

*Sơ đồ: 3.9 Sequence — Kết nối ngân hàng*

![3.9 Sequence — Kết nối ngân hàng](images/d3-9-sequence-ng-nh-p-x-c-th-c.png)

### 3.10 Sequence — Sao lưu

```mermaid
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
```

*Sơ đồ: 3.10 Sequence — Sao lưu*

![3.10 Sequence — Sao lưu](images/d3-10-sequence-ng-nh-p-x-c-th-c.png)

### 3.11 Sequence tổng

```mermaid
sequenceDiagram
    participant User as Người dùng
    participant App as Flutter App
    participant BE as Backend API
    participant AI as AI Service
    participant DB as PostgreSQL
    participant Bank as Ngân hàng (Mock)

    Note over User,Bank: === LUỒNG ĐĂNG NHẬP & DASHBOARD ===
    User->>App: Nhập email + password
    App->>BE: POST /api/auth/login
    BE->>DB: SELECT user WHERE email = ?
    DB-->>BE: user
    BE->>BE: Verify password + tạo JWT
    BE-->>App: {token, user}
    App->>App: Lưu token + chuyển Dashboard
    App->>BE: GET /api/reports/dashboard (kèm token)
    BE->>DB: SELECT SUM, COUNT các bảng
    DB-->>BE: thống kê
    BE-->>App: {income, expense, balance, count}

    Note over User,Bank: === LUỒNG THÊM GIAO DỊCH ===
    User->>App: Nhập số tiền + mô tả
    App->>BE: POST /api/transactions (chưa có category)
    BE->>AI: POST /api/ai/classify {description}
    AI-->>BE: {categoryId, confidence}
    BE->>DB: INSERT transaction WITH category
    DB-->>BE: transaction
    BE-->>App: {transaction, aiSuggestion}
    App-->>User: Hiển thị category AI gợi ý

    Note over User,Bank: === LUỒNG KIỂM TRA NGÂN SÁCH ===
    BE->>DB: SELECT budgets WHERE categoryId = ? AND month = ?
    DB-->>BE: budgets
    BE->>DB: SELECT SUM(amount) WHERE categoryId = ? AND month = ?
    DB-->>BE: spent
    BE->>BE: Tính % ngân sách đã dùng
    alt Vượt ngân sách
        BE-->>App: {budgetAlert: "Đã dùng 90% ngân sách ăn uống"}
        App-->>User: Snackbar cảnh báo
    end

    Note over User,Bank: === LUỒNG AI INSIGHTS ===
    User->>App: Bấm "AI Insights"
    App->>BE: POST /api/ai/spending-insights {month}
    BE->>DB: SELECT transactions + budgets tháng này
    BE->>DB: SELECT transactions + budgets tháng trước
    DB-->>BE: dữ liệu 2 tháng
    BE->>AI: POST /api/ai/analyze {current, previous}
    AI-->>BE: {insights, predictions, anomalies}
    BE-->>App: insights
    App-->>User: Hiển thị AI Insights Cards

    Note over User,Bank: === LUỒNG CHATBOT AI ===
    User->>App: Gõ "Tháng này tôi tiêu bao nhiêu?"
    App->>BE: POST /api/ai/chat {message, history}
    BE->>DB: SELECT chi tiêu tháng hiện tại
    DB-->>BE: data
    BE->>AI: POST /api/ai/chat {message, context}
    AI-->>BE: {reply}
    BE-->>App: {reply}
    App-->>User: "Tháng này bạn đã tiêu 12.500.000đ"

    Note over User,Bank: === LUỒNG KẾT NỐI NGÂN HÀNG ===
    User->>App: Kết nối tài khoản NH
    App->>BE: POST /api/bank-connections {bank, accountNumber}
    BE->>Bank: POST /api/mock-bank/verify {accountNumber}
    Bank-->>BE: {verified: true, balance: 50_000_000}
    BE->>DB: INSERT bank_connection
    DB-->>BE: connection
    BE-->>App: {connection, balance}
    App-->>User: "Kết nối thành công! Số dư: 50.000.000đ"
    User->>App: Đồng bộ giao dịch NH
    App->>BE: POST /api/bank-connections/{id}/sync
    BE->>Bank: GET /api/mock-bank/transactions?from=lastSync
    Bank-->>BE: [{date, amount, description}]
    BE->>DB: INSERT transactions mới
    DB-->>BE: imported
    BE-->>App: {imported: 15}
    App-->>User: "Đã đồng bộ 15 giao dịch mới"

    Note over User,Bank: === LUỒNG SAO LƯU ===
    User->>App: Xuất dữ liệu
    App->>BE: GET /api/backup/export
    BE->>DB: SELECT tất cả dữ liệu user
    DB-->>BE: all data
    BE-->>App: JSON file
    App-->>User: Download backup.json
```

*Sơ đồ: 3.11 Sequence tổng*

![3.11 Sequence tổng](images/d3-11-sequence-tong-quan.png)
### 3.12 Sequence — Admin

```mermaid
sequenceDiagram
    participant Admin as Quản trị viên
    participant App as Flutter App
    participant BE as Backend API
    participant DB as PostgreSQL

    Note over Admin,DB: === LUỒNG XEM DANH SÁCH USER ===
    Admin->>App: Mở Admin Panel
    App->>BE: GET /api/admin/users
    BE->>DB: SELECT * FROM users
    DB-->>BE: [{id, name, email, role, ...}]
    BE-->>App: List<UserResponse>
    App-->>Admin: Hiển thị danh sách user kèm role

    Note over Admin,DB: === LUỒNG NÂNG QUYỀN USER ===
    Admin->>App: Chọn user -> "Nâng lên ADMIN"
    App->>BE: PUT /api/admin/users/{id}/role {role: ADMIN}
    BE->>DB: UPDATE users SET role = 'ADMIN' WHERE id = ?
    DB-->>BE: updated
    BE-->>App: UserResponse
    App-->>Admin: "Đã nâng user lên ADMIN"

    Note over Admin,DB: === LUỒNG XOÁ USER ===
    Admin->>App: Chọn user -> "Xoá"
    App-->>Admin: Xác nhận dialog
    Admin->>App: Xác nhận xoá
    App->>BE: DELETE /api/admin/users/{id}
    BE->>DB: DELETE FROM users WHERE id = ?
    DB-->>BE: deleted
    BE-->>App: 204 No Content
    App-->>Admin: "Đã xoá user"

    Note over Admin,DB: === LUỒNG XEM THỐNG KÊ ===
    Admin->>App: Bấm "Thống kê"
    App->>BE: GET /api/admin/stats
    BE->>DB: SELECT COUNT(*) FROM users, transactions, categories, budgets, bank_accounts, recurring_transactions, bank_connections
    DB-->>BE: {totalUsers, totalTransactions, ...}
    BE-->>App: AdminStatsResponse
    App-->>Admin: Hiển thị biểu đồ 7 chỉ số
```

*Sơ đồ: 3.12 Sequence — Admin*

![3.12 Sequence — Admin](images/d3-12-sequence-admin.png)


