import { describe, it, expect } from 'vitest'
import { formatCurrency, formatMoney, formatEmploymentType } from '../formatters'

describe('formatCurrency', () => {
  it('formats USD amount', () => {
    expect(formatCurrency(95000, 'USD')).toBe('$95,000')
  })

  it('formats GBP amount', () => {
    expect(formatCurrency(75000, 'GBP')).toBe('£75,000')
  })

  it('returns dash for null', () => {
    expect(formatCurrency(null)).toBe('-')
  })

  it('returns dash for undefined', () => {
    expect(formatCurrency(undefined)).toBe('-')
  })

  it('defaults to USD when no currency provided', () => {
    expect(formatCurrency(50000)).toBe('$50,000')
  })
})

describe('formatMoney', () => {
  it('formats number with dollar sign', () => {
    expect(formatMoney(120000)).toBe('$120,000')
  })

  it('returns dash for null', () => {
    expect(formatMoney(null)).toBe('-')
  })
})

describe('formatEmploymentType', () => {
  it('converts snake_case to readable text', () => {
    expect(formatEmploymentType('full_time')).toBe('full time')
    expect(formatEmploymentType('part_time')).toBe('part time')
  })

  it('handles null gracefully', () => {
    expect(formatEmploymentType(null)).toBe('')
  })
})
