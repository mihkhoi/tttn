# Smart Finance API Reference

Base URL: `http://localhost:8080/api`

---

## Health

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/health` | No | Server health check |

---

## Authentication

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/auth/register` | No | Register new user |
| POST | `/auth/login` | No | Login with email/password |
| PUT | `/auth/change-password` | Yes | Change password |

### Register
```json
POST /auth/register
{ "fullName": "string", "email": "string", "password": "string" }

Response 200:
{ "userId": "number", "fullName": "string", "email": "string",
  "accessToken": "string", "tokenType": "Bearer", "message": "string" }
```

### Login
```json
POST /auth/login
{ "email": "string", "password": "string" }

Response 200:
{ "userId": "number", "fullName": "string", "email": "string",
  "accessToken": "string", "tokenType": "Bearer", "message": "string" }
```

### Change Password
```json
PUT /auth/change-password
Authorization: Bearer <token>
{ "currentPassword": "string", "newPassword": "string" }

Response 200: { "message": "Password changed successfully" }
```

---

## Users

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/users/me` | Yes | Get current user profile |
| PUT | `/users/me` | Yes | Update profile (fullName) |

---

## Categories

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/categories` | Yes | List all categories |
| POST | `/categories` | Yes | Create category |
| GET | `/categories/{id}` | Yes | Get category by ID |
| PUT | `/categories/{id}` | Yes | Update category |
| DELETE | `/categories/{id}` | Yes | Delete category |

---

## Transactions

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/transactions` | Yes | List all transactions |
| POST | `/transactions` | Yes | Create transaction |
| GET | `/transactions/{id}` | Yes | Get by ID |
| PUT | `/transactions/{id}` | Yes | Update |
| DELETE | `/transactions/{id}` | Yes | Delete |

---

## Budgets

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/budgets?year=&month=` | Yes | List budgets for month |
| POST | `/budgets` | Yes | Create budget |
| GET | `/budgets/{id}` | Yes | Get by ID |
| PUT | `/budgets/{id}` | Yes | Update |
| DELETE | `/budgets/{id}` | Yes | Delete |

---

## Reports

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/reports/dashboard?year=&month=` | Yes | Summary (income, expense, balance) |
| GET | `/reports/categories?year=&month=` | Yes | Category breakdown |
| GET | `/reports/trends?year=&month=` | Yes | Trend analysis vs previous month |

---

## Export

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/reports/export/transactions?format=csv|pdf&year=&month=` | Yes | Export transactions |

---

## Missions

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/missions` | Yes | List missions |
| POST | `/missions` | Yes | Create mission |
| GET | `/missions/{id}` | Yes | Get by ID |
| PUT | `/missions/{id}` | Yes | Update |
| PATCH | `/missions/{id}/status?status=` | Yes | Update mission status (0-3) |
| DELETE | `/missions/{id}` | Yes | Delete |

---

## Recurring Transactions

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/recurring-transactions` | Yes | List all recurring |
| POST | `/recurring-transactions` | Yes | Create |
| GET | `/recurring-transactions/{id}` | Yes | Get by ID |
| PUT | `/recurring-transactions/{id}` | Yes | Update |
| PATCH | `/recurring-transactions/{id}/toggle` | Yes | Toggle active/inactive |
| DELETE | `/recurring-transactions/{id}` | Yes | Delete |

Frequency values: `DAILY`, `WEEKLY`, `MONTHLY`, `YEARLY`

---

## AI

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/ai/classify` | Yes | Classify transaction description |
| POST | `/ai/chat` | Yes | Chat with AI assistant |
| POST | `/ai/spending-insights` | Yes | Analyze spending patterns |
| POST | `/ai/budget-recommendations` | Yes | Suggest budget limits |

### Classify
```json
POST /ai/classify
{ "description": "string" }

Response 200:
{ "predictedCategory": "string", "predictedType": "EXPENSE|INCOME",
  "confidence": 0.95, "matchedKeyword": null }
```

### Chat
```json
POST /ai/chat
{ "message": "string", "context": "string|null" }

Response 200: { "reply": "string", "confidence": 0.5 }
```

### Spending Insights
```json
POST /ai/spending-insights
{ "totalIncome": 0, "totalExpense": 0, "previousTotalExpense": 0,
  "categories": [{ "categoryName": "string", "currentAmount": 0, "previousAmount": 0 }] }

Response 200:
{ "insights": [{ "type": "string", "title": "string",
   "description": "string", "severity": "high|medium|low" }] }
```

### Budget Recommendations
```json
POST /ai/budget-recommendations
{ "totalIncome": 0,
  "categories": [{ "categoryName": "string", "averageSpending": 0, "maxSpending": 0 }] }

Response 200:
{ "recommendations": [{ "categoryName": "string",
   "suggestedLimit": 0, "reason": "string" }] }
```

---

## AI Service (Internal, Python FastAPI)

Base URL: `http://localhost:8000`

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/health` | Service health check |
| POST | `/api/classify-transaction` | ML-based transaction classification |
| POST | `/api/chat` | Rule-based chatbot |
| POST | `/api/spending-insights` | Spending analysis |
| POST | `/api/budget-recommendations` | Budget suggestions |
| POST | `/api/retrain` | Retrain ML model with new data |

---

## Flutter App Navigation

- `/login` → LoginScreen
- `/register` → RegisterScreen
- `/app` → AppShell (tabs: Dashboard, Transactions, Categories, Budgets, Missions, AI Chatbot, Recurring)
- `/profile` → ProfileScreen
- `/onboarding` → OnboardingScreen (first launch only)

---

## Entity Relationships

```
User (1) ──── (N) Transaction
User (1) ──── (N) Category
User (1) ──── (N) Budget
User (1) ──── (N) Mission
User (1) ──── (N) RecurringTransaction
Category (1) ──── (N) Transaction
Category (1) ──── (N) Budget
Category (1) ──── (N) Mission
Category (1) ──── (N) RecurringTransaction
```
