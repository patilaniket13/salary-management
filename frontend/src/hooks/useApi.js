import { useState, useCallback } from 'react'
import { message } from 'antd'

/**
 * Custom hook for API calls with loading/error state management.
 * Reduces boilerplate in page components.
 *
 * @param {Function} apiFunction - The API function to call
 * @param {Object} options - Configuration options
 * @param {string} options.errorMessage - Custom error message
 * @param {string} options.successMessage - Custom success message
 * @returns {{ execute, data, loading, error }}
 */
export default function useApi(apiFunction, options = {}) {
  const [data, setData] = useState(null)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState(null)

  const execute = useCallback(async (...args) => {
    setLoading(true)
    setError(null)
    try {
      const response = await apiFunction(...args)
      setData(response.data)
      if (options.successMessage) {
        message.success(options.successMessage)
      }
      return response.data
    } catch (err) {
      const errorMsg = err.response?.data?.errors?.join(', ')
        || err.response?.data?.error
        || options.errorMessage
        || 'Something went wrong'
      setError(errorMsg)
      message.error(errorMsg)
      throw err
    } finally {
      setLoading(false)
    }
  }, [apiFunction, options.errorMessage, options.successMessage])

  return { execute, data, loading, error }
}
