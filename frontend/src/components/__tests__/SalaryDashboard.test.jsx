import { render, screen } from '@testing-library/react'
import { describe, it, expect } from 'vitest'
import SummaryCards from '../SummaryCards'
import { mockSummary } from '../../test/mocks'

describe('SummaryCards', () => {
  it('renders total employees', () => {
    render(<SummaryCards summary={mockSummary} loading={false} />)
    expect(screen.getByText('Total Employees')).toBeInTheDocument()
    expect(screen.getByText('10,000')).toBeInTheDocument()
  })

  it('renders average salary', () => {
    render(<SummaryCards summary={mockSummary} loading={false} />)
    expect(screen.getByText('Average Salary')).toBeInTheDocument()
  })

  it('renders salary range', () => {
    render(<SummaryCards summary={mockSummary} loading={false} />)
    expect(screen.getByText('Min Salary')).toBeInTheDocument()
    expect(screen.getByText('Max Salary')).toBeInTheDocument()
  })

  it('renders country and title counts', () => {
    render(<SummaryCards summary={mockSummary} loading={false} />)
    expect(screen.getByText('Countries')).toBeInTheDocument()
    expect(screen.getByText('Job Titles')).toBeInTheDocument()
  })
})
