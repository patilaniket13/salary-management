// Shared formatting utilities (DRY principle)

/**
 * Formats a number as currency string.
 * @param {number} amount - The amount to format
 * @param {string} currency - ISO currency code (default: USD)
 * @returns {string} Formatted currency string
 */
export const formatCurrency = (amount, currency = 'USD') => {
  if (amount == null) return '-'
  try {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency,
      minimumFractionDigits: 0,
      maximumFractionDigits: 0,
    }).format(amount)
  } catch {
    // Fallback for unsupported currency codes
    return `$${Number(amount).toLocaleString('en-US')}`
  }
}

/**
 * Formats a number as a simple dollar string (no currency symbol from Intl).
 * Used in summary cards where we just want $XX,XXX format.
 */
export const formatMoney = (val) =>
  val != null ? `$${Number(val).toLocaleString('en-US', { minimumFractionDigits: 0 })}` : '-'

/**
 * Converts snake_case employment type to readable label.
 */
export const formatEmploymentType = (type) =>
  type?.replace(/_/g, ' ') ?? ''
