import { useState, useEffect } from 'react'
import { Space, message, Result } from 'antd'
import SummaryCards from '../components/SummaryCards'
import CountryInsights from '../components/CountryInsights'
import TitleInsights from '../components/TitleInsights'
import { getOrgSummary, getSalaryByCountry } from '../api/employees'

export default function InsightsPage() {
  const [summary, setSummary] = useState(null)
  const [countryData, setCountryData] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(false)

  useEffect(() => {
    setError(false)
    Promise.all([getOrgSummary(), getSalaryByCountry()])
      .then(([summaryRes, countryRes]) => {
        setSummary(summaryRes.data)
        setCountryData(countryRes.data)
      })
      .catch((err) => {
        console.error('[InsightsPage] Failed to load insights:', err)
        setError(true)
        message.error('Failed to load salary insights')
      })
      .finally(() => setLoading(false))
  }, [])

  if (error && !loading) {
    return (
      <Result
        status="warning"
        title="Unable to load salary insights"
        subTitle="Please check that the backend server is running and try again."
      />
    )
  }

  return (
    <Space direction="vertical" size="large" style={{ width: '100%' }}>
      <SummaryCards summary={summary} loading={loading} />
      <CountryInsights data={countryData} loading={loading} />
      <TitleInsights />
    </Space>
  )
}
