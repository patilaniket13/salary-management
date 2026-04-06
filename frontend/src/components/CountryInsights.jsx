import { Table, Card } from 'antd'
import { formatMoney } from '../utils/formatters'

const columns = [
  { title: 'Country', dataIndex: 'country', key: 'country', sorter: (a, b) => a.country.localeCompare(b.country) },
  { title: 'Employees', dataIndex: 'employee_count', key: 'employee_count', sorter: (a, b) => a.employee_count - b.employee_count },
  { title: 'Min Salary', dataIndex: 'min_salary', key: 'min_salary', render: formatMoney, sorter: (a, b) => a.min_salary - b.min_salary },
  { title: 'Max Salary', dataIndex: 'max_salary', key: 'max_salary', render: formatMoney, sorter: (a, b) => a.max_salary - b.max_salary },
  { title: 'Avg Salary', dataIndex: 'avg_salary', key: 'avg_salary', render: formatMoney, sorter: (a, b) => a.avg_salary - b.avg_salary },
]

export default function CountryInsights({ data, loading }) {
  return (
    <Card title="Salary by Country">
      <Table
        columns={columns}
        dataSource={data}
        rowKey="country"
        loading={loading}
        pagination={false}
        size="middle"
      />
    </Card>
  )
}
