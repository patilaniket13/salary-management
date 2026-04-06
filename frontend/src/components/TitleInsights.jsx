import { Table, Card, Select, Space, Alert } from 'antd'
import { useState, useEffect } from 'react'
import { getSalaryByTitle } from '../api/employees'
import { formatMoney } from '../utils/formatters'
import { COUNTRIES } from '../constants'

const columns = [
  { title: 'Job Title', dataIndex: 'job_title', key: 'job_title' },
  { title: 'Employees', dataIndex: 'employee_count', key: 'employee_count' },
  { title: 'Min Salary', dataIndex: 'min_salary', key: 'min_salary', render: formatMoney },
  { title: 'Max Salary', dataIndex: 'max_salary', key: 'max_salary', render: formatMoney },
  { title: 'Avg Salary', dataIndex: 'avg_salary', key: 'avg_salary', render: formatMoney },
]

const countryOptions = COUNTRIES.map((c) => ({ value: c, label: c }))

export default function TitleInsights() {
  const [country, setCountry] = useState('USA')
  const [data, setData] = useState([])
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState(null)

  useEffect(() => {
    if (!country) return
    setLoading(true)
    setError(null)
    getSalaryByTitle(country)
      .then((res) => setData(res.data))
      .catch((err) => {
        console.error('[TitleInsights] Failed to load:', err)
        setError('Failed to load salary data for this country')
        setData([])
      })
      .finally(() => setLoading(false))
  }, [country])

  return (
    <Card
      title="Salary by Job Title"
      extra={
        <Space>
          <span>Country:</span>
          <Select
            value={country}
            onChange={setCountry}
            style={{ width: 160 }}
            options={countryOptions}
          />
        </Space>
      }
    >
      {error && <Alert message={error} type="error" showIcon style={{ marginBottom: 16 }} />}
      <Table columns={columns} dataSource={data} rowKey="job_title" loading={loading} pagination={false} size="middle" />
    </Card>
  )
}
