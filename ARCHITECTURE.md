# Salary Management Tool — Architecture & Design

## Overview
A minimal, usable salary management tool for an HR Manager managing 10,000 employees.

## Tech Stack
- **Backend:** Ruby on Rails 7 (API mode) + SQLite3
- **Frontend:** React 18 + Vite + Ant Design (component library)
- **Testing:** RSpec (backend), Jest + React Testing Library (frontend)

## Architecture Diagram

```
┌─────────────────────────────────────┐
│           React Frontend            │
│  (Vite + Ant Design + React Router) │
│                                     │
│  ┌───────────┐  ┌────────────────┐  │
│  │ Employees │  │ Salary Insights│  │
│  │   CRUD    │  │   Dashboard    │  │
│  └─────┬─────┘  └───────┬────────┘  │
│        │                │           │
└────────┼────────────────┼───────────┘
         │   REST API     │
         ▼                ▼
┌─────────────────────────────────────┐
│         Rails API Backend           │
│                                     │
│  /api/v1/employees (CRUD)           │
│  /api/v1/salary_insights            │
│                                     │
│  ┌─────────────────────────────┐    │
│  │  Employee Model             │    │
│  │  - full_name: string        │    │
│  │  - job_title: string        │    │
│  │  - department: string       │    │
│  │  - country: string          │    │
│  │  - salary: decimal          │    │
│  │  - currency: string         │    │
│  │  - email: string            │    │
│  │  - hire_date: date          │    │
│  │  - employment_type: string  │    │
│  └─────────────┬───────────────┘    │
│                │                    │
│           SQLite3 DB                │
└─────────────────────────────────────┘
```

## API Endpoints

### Employees (CRUD)
| Method | Endpoint                  | Description          |
|--------|---------------------------|----------------------|
| GET    | /api/v1/employees         | List (paginated)     |
| GET    | /api/v1/employees/:id     | Show one employee    |
| POST   | /api/v1/employees         | Create employee      |
| PATCH  | /api/v1/employees/:id     | Update employee      |
| DELETE | /api/v1/employees/:id     | Delete employee      |

### Salary Insights
| Method | Endpoint                          | Description                        |
|--------|-----------------------------------|------------------------------------|
| GET    | /api/v1/salary_insights/by_country| Min/Max/Avg salary by country      |
| GET    | /api/v1/salary_insights/by_title  | Avg salary by job title in country |
| GET    | /api/v1/salary_insights/summary   | Org-wide summary metrics           |

## Data Model — Employee
| Field           | Type    | Constraints                  |
|-----------------|---------|------------------------------|
| full_name       | string  | required, max 200            |
| job_title       | string  | required                     |
| department      | string  | required                     |
| country         | string  | required                     |
| salary          | decimal | required, > 0                |
| currency        | string  | required, default "USD"      |
| email           | string  | required, unique, valid fmt  |
| hire_date       | date    | required                     |
| employment_type | string  | full_time/part_time/contract |

## Seed Strategy
- Read first_names.txt and last_names.txt into arrays
- Use `insert_all` for bulk inserts (batches of 1000) for performance
- Generate realistic data: random countries, job titles, salary ranges per title
- Target: 10,000 employees seeded in < 5 seconds

## TDD Approach
1. Write model validations tests → implement model
2. Write controller/request tests → implement controllers
3. Write service/query tests → implement salary insights
4. Write seed performance test → implement seed script
5. Write React component tests → implement UI

## Trade-offs
- SQLite chosen for simplicity; for production at scale, PostgreSQL recommended
- API-mode Rails (no views) keeps backend lean
- Ant Design provides polished UI components out of the box
- Pagination on employee list to handle 10k records efficiently
- Database indexes on country, job_title for fast aggregation queries
