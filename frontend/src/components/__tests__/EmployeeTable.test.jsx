import { render, screen } from '@testing-library/react'
import { describe, it, expect, vi } from 'vitest'
import EmployeeTable from '../EmployeeTable'
import { mockEmployees, mockMeta } from '../../test/mocks'

describe('EmployeeTable', () => {
  const defaultProps = {
    employees: mockEmployees,
    meta: mockMeta,
    loading: false,
    onPageChange: vi.fn(),
    onEdit: vi.fn(),
    onDelete: vi.fn(),
  }

  it('renders employee names', () => {
    render(<EmployeeTable {...defaultProps} />)
    expect(screen.getByText('John Doe')).toBeInTheDocument()
    expect(screen.getByText('Jane Smith')).toBeInTheDocument()
  })

  it('renders job titles', () => {
    render(<EmployeeTable {...defaultProps} />)
    expect(screen.getByText('Software Engineer')).toBeInTheDocument()
    expect(screen.getByText('Designer')).toBeInTheDocument()
  })

  it('renders country info', () => {
    render(<EmployeeTable {...defaultProps} />)
    expect(screen.getByText('USA')).toBeInTheDocument()
    expect(screen.getByText('UK')).toBeInTheDocument()
  })

  it('shows loading state', () => {
    render(<EmployeeTable {...defaultProps} loading={true} />)
    expect(document.querySelector('.ant-spin')).toBeInTheDocument()
  })

  it('renders empty state when no employees', () => {
    render(<EmployeeTable {...defaultProps} employees={[]} meta={{ ...mockMeta, total_count: 0 }} />)
    expect(document.querySelector('.ant-empty')).toBeInTheDocument()
  })
})
