import axios from 'axios'

const API_BASE = import.meta.env.VITE_API_URL || 'http://localhost:3000'

const client = axios.create({
  baseURL: `${API_BASE}/api/v1`,
  headers: { 'Content-Type': 'application/json' },
  timeout: 15000, // 15s timeout — don't hang forever
})

// Response interceptor — log errors globally, let callers handle them
client.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.code === 'ECONNABORTED') {
      console.error('[API] Request timed out')
    } else if (!error.response) {
      console.error('[API] Network error — backend may be down')
    } else {
      console.error(`[API] ${error.response.status}: ${error.response.data?.error || error.message}`)
    }
    return Promise.reject(error)
  }
)

export default client
