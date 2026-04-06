import { Card, Col, Row, Statistic, Spin } from 'antd'
import {
  TeamOutlined,
  DollarOutlined,
  GlobalOutlined,
  SolutionOutlined,
} from '@ant-design/icons'
import { formatMoney } from '../utils/formatters'

const CARDS = [
  { key: 'total_employees', title: 'Total Employees', icon: <TeamOutlined />, format: (v) => v?.toLocaleString() },
  { key: 'avg_salary', title: 'Average Salary', icon: <DollarOutlined />, format: formatMoney },
  { key: 'min_salary', title: 'Min Salary', icon: <DollarOutlined />, format: formatMoney },
  { key: 'max_salary', title: 'Max Salary', icon: <DollarOutlined />, format: formatMoney },
  { key: 'total_countries', title: 'Countries', icon: <GlobalOutlined />, format: (v) => v },
  { key: 'total_job_titles', title: 'Job Titles', icon: <SolutionOutlined />, format: (v) => v },
]

export default function SummaryCards({ summary, loading }) {
  if (loading) return <Spin size="large" />
  if (!summary) return null

  return (
    <Row gutter={[16, 16]}>
      {CARDS.map(({ key, title, icon, format }) => (
        <Col xs={24} sm={12} md={8} lg={4} key={key}>
          <Card>
            <Statistic title={title} value={format(summary[key])} prefix={icon} />
          </Card>
        </Col>
      ))}
    </Row>
  )
}
