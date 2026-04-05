# Salary Management Tool

A full-stack salary management application for HR Managers to manage 10,000 employees with salary insights.

## Tech Stack

- **Backend:** Ruby on Rails 8 (API mode) + SQLite3
- **Frontend:** React 19 + Vite + Ant Design 6
- **Testing:** RSpec (36 tests) + Vitest (12 tests)

## Quick Start

### Backend
```bash
cd backend
bundle install
rails db:create db:migrate db:seed
rails server
```

### Frontend
```bash
cd frontend
npm install
npm run dev
```

Open http://localhost:5173 in your browser.

## Running Tests

### Backend (RSpec)
```bash
cd backend
bundle exec rspec
```

### Frontend (Vitest)
```bash
cd frontend
npm test
```

## Features

### Employee Management
- Add, view, update, delete employees
- Search by name, filter by country
- Paginated table (20 per page) for 10k records

### Salary Insights Dashboard
- Organization-wide summary (total employees, avg/min/max salary)
- Salary statistics by country (min, max, avg, count)
- Salary by job title within a selected country

## Seed Performance
10,000 employees seeded in ~0.5 seconds using `insert_all` batch inserts.

## TDD Approach
All code was developed test-first:
1. Model validations & scopes tested → then implemented
2. Request specs for CRUD & insights → then controllers built
3. Component render tests → then React components built

See `ARCHITECTURE.md` for detailed design decisions.
