import { Table, Button, Space, Popconfirm, Tag } from 'antd'
import { EditOutlined, DeleteOutlined } from '@ant-design/icons'
import { formatCurrency, formatEmploymentType } from '../utils/formatters'
import { EMPLOYMENT_TYPE_COLORS } from '../constants'

const buildColumns = (onEdit, onDelete) => [
  {
    title: 'Name',
    dataIndex: 'full_name',
    key: 'full_name',
    sorter: (a, b) => a.full_name.localeCompare(b.full_name),
  },
  {
    title: 'Job Title',
    dataIndex: 'job_title',
    key: 'job_title',
  },
  {
    title: 'Department',
    dataIndex: 'department',
    key: 'department',
  },
  {
    title: 'Country',
    dataIndex: 'country',
    key: 'country',
  },
  {
    title: 'Salary',
    dataIndex: 'salary',
    key: 'salary',
    render: (salary, record) => formatCurrency(salary, record.currency),
    sorter: (a, b) => parseFloat(a.salary) - parseFloat(b.salary),
  },
  {
    title: 'Type',
    dataIndex: 'employment_type',
    key: 'employment_type',
    render: (type) => (
      <Tag color={EMPLOYMENT_TYPE_COLORS[type]}>
        {formatEmploymentType(type)}
      </Tag>
    ),
  },
  {
    title: 'Hire Date',
    dataIndex: 'hire_date',
    key: 'hire_date',
    sorter: (a, b) => new Date(a.hire_date) - new Date(b.hire_date),
  },
  {
    title: 'Actions',
    key: 'actions',
    render: (_, record) => (
      <Space>
        <Button
          type="link"
          icon={<EditOutlined />}
          onClick={() => onEdit(record)}
          aria-label={`Edit ${record.full_name}`}
        />
        <Popconfirm
          title="Delete this employee?"
          onConfirm={() => onDelete(record.id)}
          okText="Yes"
          cancelText="No"
        >
          <Button
            type="link"
            danger
            icon={<DeleteOutlined />}
            aria-label={`Delete ${record.full_name}`}
          />
        </Popconfirm>
      </Space>
    ),
  },
]

export default function EmployeeTable({ employees, meta, loading, onPageChange, onEdit, onDelete }) {
  const columns = buildColumns(onEdit, onDelete)

  return (
    <Table
      columns={columns}
      dataSource={employees}
      rowKey="id"
      loading={loading}
      pagination={{
        current: meta?.current_page || 1,
        total: meta?.total_count || 0,
        pageSize: meta?.per_page || 20,
        showSizeChanger: false,
        showTotal: (total) => `Total ${total} employees`,
        onChange: onPageChange,
      }}
    />
  )
}
