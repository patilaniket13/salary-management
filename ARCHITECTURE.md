# Architecture & Design Decisions

## Overview

A minimal yet usable salary management tool for an HR Manager managing 10,000 employees. Built with a service-oriented Rails API backend and a React SPA frontend.

## System Architecture

```
┌─────────────────────────────────────────┐
│         React 19 Frontend (Vite)        │
│                                         │
│  ErrorBoundary (crash recovery)         │
│    ├── EmployeesPage                    │
│    │   ├── EmployeeTable (sortable)     │
│    │   └── EmployeeForm (modal)         │
│    └── InsightsPage                     │
│        ├── SummaryCards (6 metrics)     │
│        ├── CountryInsights (table)      │
│        └── TitleInsights (filterable)   │
│                                         │
│  Shared: constants/, formatters, useApi │
└────────────────┬────────────────────────┘
                 │ axios (REST JSON)
                 ▼
┌─────────────────────────────────────────┐
│        Rails 8 API Backend              │
│                                         │
│  BaseController                         │
│    rescue_from: 404, 400, 422, 500      │
│    ├── EmployeesController (thin)       │
│    │   └── EmployeeFilterService        │
│    └── SalaryInsightsController (thin)  │
│        └── SalaryInsightsService        │
│                                         │
│  Employee Model                         │
│    ├── EmployeeValidatable (concern)    │
│    └── EmployeeSearchable (concern)     │
│                                         │
│  SQLite3 + Indexes                      │
│    ├── country, job_title, department   │
│    ├── email (unique)                   │
│    └── [country, job_title] (composite) │
└─────────────────────────────────────────┘
```

## Why This Architecture

### Service Layer Pattern
Controllers should be thin. Business logic lives in services:
- `SalaryInsightsService` — all salary analytics (SQL aggregation, formatting)
- `EmployeeFilterService` — builds filtered/paginated queries from params

This makes logic testable in isolation, reusable, and keeps controllers under 60 lines.

### Model Concerns (SRP)
Instead of a fat model with 70+ lines, the Employee model is 3 lines:
```ruby
class Employee < ApplicationRecord
  include EmployeeValidatable
  include EmployeeSearchable
end
```
Each concern has one reason to change. Validation rules change? Edit EmployeeValidatable. New scope needed? Edit EmployeeSearchable.

### Centralized Error Handling
`BaseController` rescues all exceptions:
- `RecordNotFound` → 404 JSON
- `ParameterMissing` → 400 JSON  
- `StandardError` → 500 JSON (catch-all, never returns raw HTML)

Every error is logged with context. No exception crashes the API.

### Frontend Error Strategy
- `ErrorBoundary` wraps all routes — component crash shows friendly UI
- API client has response interceptor for network/timeout errors
- Every page has try/catch with `message.error()` feedback
- No silent `console.error` — users always see what went wrong

## Database Design

### Why These Indexes
```sql
-- Most common filter in UI
CREATE INDEX index_employees_on_country ON employees(country);

-- Used in salary insights by_title
CREATE INDEX index_employees_on_job_title ON employees(job_title);

-- Composite for the most expensive query (title stats within country)
CREATE INDEX index_employees_on_country_and_job_title ON employees(country, job_title);

-- Unique constraint enforced at DB level
CREATE UNIQUE INDEX index_employees_on_email ON employees(email);
```

### Why SQLite
- Zero configuration — `rails db:create` just works
- Good enough for 10k records with proper indexes
- For production: swap to PostgreSQL (just change `database.yml`)

## Seed Performance

Target: 10,000 employees in under 5 seconds.
Actual: **~0.5 seconds**.

How:
- `insert_all` bypasses ActiveRecord callbacks and validations
- Batch size of 1,000 reduces DB round trips
- Name files read into memory once (not per-record)
- No Faker in seed (too slow) — custom random data generation

## Key Trade-offs

| Decision | Trade-off |
|----------|-----------|
| SQLite over PostgreSQL | Simpler setup, but no concurrent writes or advanced JSON queries |
| No authentication | Out of scope — would add Devise + JWT for production |
| No pagination on insights | 10 countries × 40 titles is small enough; would paginate at scale |
| Ant Design over custom CSS | Faster development, but larger bundle (~380KB gzipped) |
| No WebSocket/real-time | CRUD is request-response; real-time not needed for this use case |
| `insert_all` over `create` in seed | 20x faster, but skips validations — acceptable for seed data |
