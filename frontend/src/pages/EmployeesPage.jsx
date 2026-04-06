import { useState, useEffect, useCallback } from 'react'
import { Button, Input, Select, Space, message, Card } from 'antd'
import { PlusOutlined, SearchOutlined } from '@ant-design/icons'
import EmployeeTable from '../components/EmployeeTable'
import EmployeeForm from '../components/EmployeeForm'
import { getEmployees, createEmployee, updateEmployee, deleteEmployee } from '../api/employees'
import { COUNTRIES } from '../constants'

const countryOptions = COUNTRIES.map((c) => ({ value: c, label: c }))

export default function EmployeesPage() {
  const [employees, setEmployees] = useState([])
  const [meta, setMeta] = useState({})
  const [loading, setLoading] = useState(false)
  const [formOpen, setFormOpen] = useState(false)
  const [formLoading, setFormLoading] = useState(false)
  const [editingEmployee, setEditingEmployee] = useState(null)
  const [filters, setFilters] = useState({ page: 1, search: '', country: '' })

  const fetchEmployees = useCallback(async () => {
    setLoading(true)
    try {
      const params = { page: filters.page }
      if (filters.search) params.search = filters.search
      if (filters.country) params.country = filters.country
      const res = await getEmployees(params)
      setEmployees(res.data.employees)
      setMeta(res.data.meta)
    } catch {
      message.error('Failed to load employees')
    } finally {
      setLoading(false)
    }
  }, [filters])

  useEffect(() => { fetchEmployees() }, [fetchEmployees])

  const closeForm = () => {
    setFormOpen(false)
    setEditingEmployee(null)
  }

  const handleSubmit = async (values) => {
    setFormLoading(true)
    try {
      if (editingEmployee) {
        await updateEmployee(editingEmployee.id, values)
        message.success('Employee updated')
      } else {
        await createEmployee(values)
        message.success('Employee created')
      }
      closeForm()
      fetchEmployees()
    } catch (err) {
      message.error(err.response?.data?.errors?.join(', ') || 'Operation failed')
    } finally {
      setFormLoading(false)
    }
  }

  const handleDelete = async (id) => {
    try {
      await deleteEmployee(id)
      message.success('Employee deleted')
      fetchEmployees()
    } catch {
      message.error('Failed to delete employee')
    }
  }

  const openCreateForm = () => {
    setEditingEmployee(null)
    setFormOpen(true)
  }

  const openEditForm = (employee) => {
    setEditingEmployee(employee)
    setFormOpen(true)
  }

  const updateFilter = (key, value) => {
    setFilters((prev) => ({ ...prev, [key]: value, page: 1 }))
  }

  return (
    <div>
      <Card style={{ marginBottom: 16 }}>
        <Space wrap>
          <Input
            placeholder="Search by name..."
            prefix={<SearchOutlined />}
            value={filters.search}
            onChange={(e) => updateFilter('search', e.target.value)}
            style={{ width: 250 }}
            allowClear
          />
          <Select
            placeholder="Filter by country"
            value={filters.country || undefined}
            onChange={(val) => updateFilter('country', val || '')}
            style={{ width: 180 }}
            allowClear
            options={countryOptions}
          />
          <Button type="primary" icon={<PlusOutlined />} onClick={openCreateForm}>
            Add Employee
          </Button>
        </Space>
      </Card>

      <EmployeeTable
        employees={employees}
        meta={meta}
        loading={loading}
        onPageChange={(page) => setFilters((prev) => ({ ...prev, page }))}
        onEdit={openEditForm}
        onDelete={handleDelete}
      />

      <EmployeeForm
        open={formOpen}
        onCancel={closeForm}
        onSubmit={handleSubmit}
        loading={formLoading}
        initialValues={editingEmployee}
      />
    </div>
  )
}
