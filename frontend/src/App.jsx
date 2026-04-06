import { BrowserRouter, Routes, Route, Link, Navigate } from 'react-router-dom'
import { Layout, Menu, ConfigProvider, theme } from 'antd'
import { TeamOutlined, BarChartOutlined } from '@ant-design/icons'
import { useState } from 'react'
import ErrorBoundary from './components/ErrorBoundary'
import EmployeesPage from './pages/EmployeesPage'
import InsightsPage from './pages/InsightsPage'

const { Header, Content, Sider } = Layout

const menuItems = [
  { key: 'employees', icon: <TeamOutlined />, label: <Link to="/employees">Employees</Link> },
  { key: 'insights', icon: <BarChartOutlined />, label: <Link to="/insights">Salary Insights</Link> },
]

export default function App() {
  const [collapsed, setCollapsed] = useState(false)

  return (
    <ConfigProvider theme={{ algorithm: theme.defaultAlgorithm }}>
      <BrowserRouter>
        <Layout style={{ minHeight: '100vh' }}>
          <Sider collapsible collapsed={collapsed} onCollapse={setCollapsed}>
            <div style={{ height: 32, margin: 16, color: '#fff', textAlign: 'center', fontWeight: 'bold', fontSize: collapsed ? 14 : 18 }}>
              {collapsed ? 'SM' : 'Salary Mgmt'}
            </div>
            <Menu theme="dark" defaultSelectedKeys={['employees']} items={menuItems} />
          </Sider>
          <Layout>
            <Header style={{ padding: '0 24px', background: '#fff', fontSize: 20, fontWeight: 600 }}>
              HR Salary Management
            </Header>
            <Content style={{ margin: 24 }}>
              <ErrorBoundary>
                <Routes>
                  <Route path="/employees" element={<EmployeesPage />} />
                  <Route path="/insights" element={<InsightsPage />} />
                  <Route path="*" element={<Navigate to="/employees" replace />} />
                </Routes>
              </ErrorBoundary>
            </Content>
          </Layout>
        </Layout>
      </BrowserRouter>
    </ConfigProvider>
  )
}
