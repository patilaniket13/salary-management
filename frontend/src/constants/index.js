// Single source of truth for shared constants (DRY principle)

export const COUNTRIES = [
  'USA', 'India', 'Germany', 'UK', 'Canada',
  'Australia', 'France', 'Japan', 'Brazil', 'Mexico',
]

export const DEPARTMENTS = [
  'Engineering', 'Product', 'Design', 'Marketing',
  'Sales', 'HR', 'Finance', 'Operations',
]

export const CURRENCIES = ['USD', 'EUR', 'GBP', 'INR', 'CAD', 'AUD', 'JPY', 'BRL', 'MXN']

export const EMPLOYMENT_TYPES = [
  { value: 'full_time', label: 'Full Time' },
  { value: 'part_time', label: 'Part Time' },
  { value: 'contract', label: 'Contract' },
]

export const EMPLOYMENT_TYPE_COLORS = {
  full_time: 'green',
  part_time: 'blue',
  contract: 'orange',
}
