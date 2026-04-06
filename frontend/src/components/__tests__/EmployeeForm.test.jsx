import { render, screen } from '@testing-library/react'
import { describe, it, expect, vi } from 'vitest'
import EmployeeForm from '../EmployeeForm'

describe('EmployeeForm', () => {
  const defaultProps = {
    open: true,
    onCancel: vi.fn(),
    onSubmit: vi.fn(),
    loading: false,
    initialValues: null,
  }

  it('renders form fields', () => {
    render(<EmployeeForm {...defaultProps} />)
    expect(screen.getByText('Full Name')).toBeInTheDocument()
    expect(screen.getByText('Job Title')).toBeInTheDocument()
    expect(screen.getByText('Department')).toBeInTheDocument()
    expect(screen.getByText('Country')).toBeInTheDocument()
    expect(screen.getByText('Salary')).toBeInTheDocument()
    expect(screen.getByText('Email')).toBeInTheDocument()
  })

  it('shows Add Employee title when no initial values', () => {
    render(<EmployeeForm {...defaultProps} />)
    expect(screen.getByText('Add Employee')).toBeInTheDocument()
  })

  it('shows Edit Employee title when initial values provided', () => {
    render(<EmployeeForm {...defaultProps} initialValues={{ full_name: 'Test' }} />)
    expect(screen.getByText('Edit Employee')).toBeInTheDocument()
  })
})
