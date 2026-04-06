export const mockEmployees = [
  {
    id: 1,
    full_name: 'John Doe',
    job_title: 'Software Engineer',
    department: 'Engineering',
    country: 'USA',
    salary: '95000.0',
    currency: 'USD',
    email: 'john@example.com',
    hire_date: '2023-01-15',
    employment_type: 'full_time',
  },
  {
    id: 2,
    full_name: 'Jane Smith',
    job_title: 'Designer',
    department: 'Design',
    country: 'UK',
    salary: '75000.0',
    currency: 'GBP',
    email: 'jane@example.com',
    hire_date: '2022-06-01',
    employment_type: 'full_time',
  },
]

export const mockMeta = {
  current_page: 1,
  total_pages: 1,
  total_count: 2,
  per_page: 20,
}

export const mockCountryStats = [
  { country: 'USA', min_salary: 50000, max_salary: 200000, avg_salary: 110000, employee_count: 5000 },
  { country: 'UK', min_salary: 40000, max_salary: 150000, avg_salary: 85000, employee_count: 2000 },
]

export const mockTitleStats = [
  { job_title: 'Software Engineer', avg_salary: 120000, min_salary: 70000, max_salary: 180000, employee_count: 500 },
  { job_title: 'Designer', avg_salary: 85000, min_salary: 50000, max_salary: 140000, employee_count: 200 },
]

export const mockSummary = {
  total_employees: 10000,
  avg_salary: 95000.5,
  min_salary: 30000,
  max_salary: 220000,
  total_countries: 10,
  total_job_titles: 40,
  total_departments: 8,
}
