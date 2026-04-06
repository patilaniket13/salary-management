# Salary Management Tool

A full-stack salary management application built for an HR Manager persona to manage 10,000 employees with real-time salary insights. Built with strict TDD (Red → Green → Refactor) methodology using AI-assisted development.

## Tech Stack

| Layer | Technology | Why |
|-------|-----------|-----|
| Backend | Ruby on Rails 8 (API mode) | Mature, convention-over-configuration, fast to build REST APIs |
| Database | SQLite3 | Zero-config, perfect for assessment scope; PostgreSQL for production |
| Frontend | React 19 + Vite | Fast HMR, modern React with hooks |
| UI Library | Ant Design 6 | Production-ready components, tables, forms, charts out of the box |
| Backend Tests | RSpec + FactoryBot + Shoulda Matchers | Expressive, readable specs with powerful matchers |
| Frontend Tests | Vitest + React Testing Library | Fast, jsdom-based, tests user behavior not implementation |

## Quick Start

### Backend
```bash
cd backend
bundle install
rails db:create db:migrate db:seed    # Seeds 10k employees in ~0.5s
rails server                          # Runs on http://localhost:3000
```

### Frontend
```bash
cd frontend
npm install
npm run dev                           # Runs on http://localhost:5173
```

### Running Tests
```bash
# Backend — 101 tests
cd backend && bundle exec rspec

# Frontend — 24 tests
cd frontend && npm test
```

---

## Features

### Employee Management (CRUD)
- Add, view, update, and delete employees via a responsive UI
- Search employees by name (partial match, case-insensitive)
- Filter by country with dropdown selector
- Paginated table (20 per page) handling 10,000 records smoothly
- Inline edit/delete with confirmation dialogs

### Salary Insights Dashboard
- **Organization Summary**: total employees, avg/min/max salary, country & title counts
- **Salary by Country**: min, max, avg salary and headcount per country (sortable)
- **Salary by Job Title**: avg salary breakdown by title within a selected country

### Employee Data Model
| Field | Type | Constraints |
|-------|------|-------------|
| full_name | string | required, max 200 chars |
| job_title | string | required |
| department | string | required |
| country | string | required |
| salary | decimal(12,2) | required, must be > 0 |
| currency | string | required, default "USD" |
| email | string | required, unique, valid format |
| hire_date | date | required |
| employment_type | string | full_time / part_time / contract |

---

## Architecture

```
┌─────────────────────────────────────────┐
│         React 19 Frontend (Vite)        │
│  ┌─────────────┐  ┌──────────────────┐  │
│  │ Employees   │  │ Salary Insights  │  │
│  │ CRUD Page   │  │ Dashboard Page   │  │
│  └──────┬──────┘  └───────┬──────────┘  │
│         │    axios REST    │             │
└─────────┼─────────────────┼─────────────┘
          ▼                 ▼
┌─────────────────────────────────────────┐
│        Rails 8 API Backend              │
│                                         │
│  Controllers (thin)                     │
│    ├── BaseController (error handling)  │
│    ├── EmployeesController (CRUD)       │
│    └── SalaryInsightsController         │
│                                         │
│  Services (business logic)              │
│    ├── EmployeeFilterService            │
│    └── SalaryInsightsService            │
│                                         │
│  Model + Concerns                       │
│    ├── Employee                         │
│    ├── EmployeeValidatable              │
│    └── EmployeeSearchable              │
│                                         │
│  SQLite3 (indexed)                      │
└─────────────────────────────────────────┘
```

### API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/v1/employees | List employees (paginated, filterable) |
| GET | /api/v1/employees/:id | Get single employee |
| POST | /api/v1/employees | Create employee |
| PATCH | /api/v1/employees/:id | Update employee |
| DELETE | /api/v1/employees/:id | Delete employee |
| GET | /api/v1/salary_insights/by_country | Salary stats grouped by country |
| GET | /api/v1/salary_insights/by_title?country=USA | Salary stats by job title in country |
| GET | /api/v1/salary_insights/summary | Organization-wide summary metrics |

---

## TDD Approach — Red → Green → Refactor

This project strictly follows Uncle Bob's Three Laws of TDD. Every feature was built in this cycle:

1. **🔴 RED** — Write a failing test first (commit prefixed `test(red):`)
2. **🟢 GREEN** — Write the minimal code to make it pass (commit prefixed `feat(green):`)
3. **🔵 REFACTOR** — Clean up without changing behavior (commit prefixed `refactor:`)

### How TDD Shaped the Commit History

The commit history is designed to be read chronologically. Each commit tells a story:

```
test(red):    add Employee validation tests — all failing
feat(green):  implement Employee validations via concern
test(red):    add Employee scope tests — all failing
feat(green):  implement Employee scopes via EmployeeSearchable concern
refactor:     extract model logic into concerns for Single Responsibility
```

### TDD Cycles in This Project

| Cycle | Red (Tests) | Green (Implementation) | Refactor |
|-------|-------------|----------------------|----------|
| Model Validations | 15 validation tests | EmployeeValidatable concern | Extract to concern (SRP) |
| Model Scopes | 15 scope tests | EmployeeSearchable concern | Scope chaining, SQL safety |
| SalaryInsightsService | 12 service tests | Service with SQL aggregation | DRY private helpers |
| EmployeeFilterService | 11 filter tests | Filter + paginate service | Small private methods (OCP) |
| Employees API | 18 request specs | EmployeesController | pagination_meta helper |
| Salary Insights API | 10 request specs | SalaryInsightsController | Logging improvements |
| Error Handling | 10 edge case tests | BaseController rescue_from | Backtrace logging |
| Formatters | 9 utility tests | formatCurrency, formatMoney | Extract constants (DRY) |
| EmployeeTable | 5 render tests | Table with sort/pagination | buildColumns extraction |
| EmployeeForm | 3 render tests | Modal form with validation | toSelectOptions helper |
| SummaryCards | 4 render tests | Data-driven card rendering | CARDS config array |
| ErrorBoundary | 3 render tests | Class component boundary | Wrap all routes |

### Test Coverage Summary

| Layer | Tests | What's Covered |
|-------|-------|----------------|
| Model | 30 | Validations, scopes, edge cases, SQL injection safety |
| Services | 23 | SalaryInsightsService, EmployeeFilterService, custom scopes |
| Request (CRUD) | 28 | All endpoints, pagination, filters, error responses |
| Request (Insights) | 10 | Country stats, title stats, summary, empty DB |
| Error Handling | 10 | 500 catch-all, service failures, missing params |
| Utilities | 9 | Currency formatting, null handling, snake_case |
| Components | 12 | Table, form, summary cards rendering |
| ErrorBoundary | 3 | Crash recovery, fallback UI |
| **Total** | **125** | |

---

## Design Decisions & SOLID Principles

### Single Responsibility (SRP)
- **Employee model** is 3 lines — includes only concerns
- **EmployeeValidatable**: owns validation rules only
- **EmployeeSearchable**: owns query scopes only
- **Controllers are thin**: delegate to services, no business logic

### Open/Closed Principle (OCP)
- **SalaryInsightsService** accepts a custom scope via constructor — extend without modifying
- **EmployeeFilterService** chains scopes — add new filters without touching existing ones

### DRY (Don't Repeat Yourself)
- **Backend**: `render_validation_errors()` in BaseController, `aggregate_columns()` in service
- **Frontend**: shared `constants/`, `formatters.js`, `useApi` hook — used across 5+ components
- **SummaryCards**: data-driven CARDS array instead of 6 copy-pasted blocks

### Error Handling Strategy
- **Backend**: `BaseController` with `rescue_from` for RecordNotFound (404), ParameterMissing (400), StandardError (500)
- **Frontend**: `ErrorBoundary` wraps all routes — crash shows friendly UI, not white screen
- **API Client**: axios interceptor logs network/timeout errors globally
- **Pages**: every API call has try/catch with user-facing error messages
- **No silent failures**: replaced `console.error` with Alert components and message.error

### Performance Considerations
- **Seed script**: `insert_all` in batches of 1,000 — 10k records in ~0.5 seconds
- **Database indexes**: country, job_title, department, email (unique), composite [country, job_title]
- **Pagination**: 20 per page default, prevents loading 10k records at once
- **SQL aggregation**: salary insights computed in DB, not in Ruby

---

## AI Usage Transparency

This project was built leveraging modern AI coding assistants to to accelerate boilerplate generation and testing. All architectural decisions, design patterns (Service Objects, Concerns, Centralized Error Handling), and domain logic were driven by my expertise and strict adherence to TDD principles.

AI was used as a pair explorer to validate edge cases and generate scaffold code, guided by precise, high-level engineering prompts such as:

1. *"Extract salary analytics into a dedicated service class following SRP. The service should accept a custom ActiveRecord scope via constructor for Open/Closed compliance — so we can filter by country or department without modifying the service."*

2. *"Generate RSpec request specs for the employees CRUD API. Cover pagination edge cases (beyond-range page), duplicate email on create, partial update of multiple fields, and 404 for non-existent resources on update and delete."*

3. *"Refactor the Employee model — extract validations into an `EmployeeValidatable` concern and scopes into `EmployeeSearchable`. The model should only include concerns, nothing else. Make sure `search_by_name` uses `sanitize_sql_like` with ESCAPE clause for SQLite compatibility."*

4. *"Add a BaseController with `rescue_from` for RecordNotFound, ParameterMissing, StatementInvalid, and a StandardError catch-all. Every error must return JSON, never raw HTML. Log backtrace on 500s for production debugging."*

5. *"Create a React ErrorBoundary that catches render crashes and shows an Ant Design Result fallback with a retry button. Write the tests first — test that children render normally, that a throwing component shows the fallback, and that the broken component is not rendered."*

6. *"Build a seed script that generates 10,000 employees in under 1 second. Use `insert_all` in batches of 1,000, generate names from first_names.txt + last_names.txt, and assign realistic salary ranges per job title. Wrap it in an EmployeeSeeder class with a SeedData module."*

### What Was Entirely My Thinking
- **Architecture decisions**: Service layer pattern, concern extraction, thin controllers — based on my experience with Rails at scale
- **TDD discipline**: I enforced the strict Red → Green → Refactor cycle and verified tests actually fail before implementing
- **Data model design**: Fields, indexes (composite `[country, job_title]`), constraints — driven by HR Manager persona and query patterns
- **Error handling strategy**: Identified gaps (no 500 catch-all, silent frontend errors) and designed the rescue chain
- **Trade-off decisions**: SQLite vs PostgreSQL, Ant Design vs alternatives, what to paginate, what to index
- **Code review**: Every AI-generated line was read, understood, and often modified before committing

---

## Seed Strategy

Names are generated by combining values from `first_names.txt` (100 names) and `last_names.txt` (100 names) as required.

```ruby
# Performance: ~0.5 seconds for 10,000 records
EmployeeSeeder class:
  - Reads name files into memory once
  - Builds records in batches of 1,000
  - Uses insert_all (bypasses ActiveRecord callbacks)
  - Realistic salary ranges per job title (40 titles across 8 departments)
  - Country-specific currencies
  - Benchmark logging for performance monitoring
```

---

## Trade-offs

| Decision | Chosen | Alternative | Why |
|----------|--------|-------------|-----|
| Database | SQLite3 | PostgreSQL | Zero-config for assessment; PG for production scale |
| Rails mode | API-only | Full Rails | No server-side views needed; keeps backend lean |
| UI Library | Ant Design | Material UI | Better table/form components out of the box |
| State management | useState/useCallback | Redux/Zustand | App is simple enough; no global state needed |
| Auth | None | JWT/Devise | Out of scope for this assessment |
| Deployment | Local | Docker/Heroku | Focus on code quality over infra |

---

## Project Structure

```
salary-management/
├── ARCHITECTURE.md          # Detailed architecture & design doc
├── README.md                # This file
├── backend/                 # Rails 8 API
│   ├── app/
│   │   ├── controllers/api/v1/
│   │   │   ├── base_controller.rb        # Error handling, logging
│   │   │   ├── employees_controller.rb   # CRUD (thin)
│   │   │   └── salary_insights_controller.rb
│   │   ├── models/
│   │   │   ├── employee.rb               # 3 lines — includes concerns
│   │   │   └── concerns/
│   │   │       ├── employee_validatable.rb
│   │   │       └── employee_searchable.rb
│   │   └── services/
│   │       ├── salary_insights_service.rb  # Analytics business logic
│   │       └── employee_filter_service.rb  # Filter/paginate logic
│   ├── db/
│   │   ├── seeds.rb                      # 10k employees in ~0.5s
│   │   ├── first_names.txt
│   │   └── last_names.txt
│   └── spec/
│       ├── models/employee_spec.rb       # 30 tests
│       ├── services/                     # 23 tests
│       └── requests/                     # 48 tests
├── frontend/                # React 19 + Vite
│   └── src/
│       ├── api/             # Axios client + API functions
│       ├── components/      # Reusable UI components
│       ├── constants/       # Shared constants (DRY)
│       ├── hooks/           # useApi custom hook
│       ├── pages/           # EmployeesPage, InsightsPage
│       ├── utils/           # Formatters
│       └── test/            # Setup + mock fixtures
```

---

