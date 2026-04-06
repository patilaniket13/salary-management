import { Modal, Form, Input, InputNumber, Select, DatePicker } from 'antd'
import { useEffect } from 'react'
import dayjs from 'dayjs'
import { COUNTRIES, DEPARTMENTS, CURRENCIES, EMPLOYMENT_TYPES } from '../constants'

const toSelectOptions = (items) => items.map((item) => ({ value: item, label: item }))

export default function EmployeeForm({ open, onCancel, onSubmit, loading, initialValues }) {
  const [form] = Form.useForm()
  const isEdit = !!initialValues

  useEffect(() => {
    if (open && initialValues) {
      form.setFieldsValue({
        ...initialValues,
        hire_date: initialValues.hire_date ? dayjs(initialValues.hire_date) : null,
      })
    } else if (open) {
      form.resetFields()
    }
  }, [open, initialValues, form])

  const handleOk = async () => {
    try {
      const values = await form.validateFields()
      onSubmit({
        ...values,
        hire_date: values.hire_date?.format('YYYY-MM-DD'),
      })
    } catch {
      // Validation errors are displayed inline by Ant Design
    }
  }

  return (
    <Modal
      title={isEdit ? 'Edit Employee' : 'Add Employee'}
      open={open}
      onOk={handleOk}
      onCancel={onCancel}
      confirmLoading={loading}
      destroyOnHidden
      width={600}
    >
      <Form form={form} layout="vertical" initialValues={{ currency: 'USD', employment_type: 'full_time' }}>
        <Form.Item name="full_name" label="Full Name" rules={[{ required: true, message: 'Please enter full name' }]}>
          <Input placeholder="Enter full name" />
        </Form.Item>
        <Form.Item name="email" label="Email" rules={[{ required: true, type: 'email', message: 'Please enter valid email' }]}>
          <Input placeholder="Enter email" />
        </Form.Item>
        <Form.Item name="job_title" label="Job Title" rules={[{ required: true, message: 'Please enter job title' }]}>
          <Input placeholder="Enter job title" />
        </Form.Item>
        <Form.Item name="department" label="Department" rules={[{ required: true }]}>
          <Select placeholder="Select department" options={toSelectOptions(DEPARTMENTS)} />
        </Form.Item>
        <Form.Item name="country" label="Country" rules={[{ required: true }]}>
          <Select placeholder="Select country" options={toSelectOptions(COUNTRIES)} showSearch />
        </Form.Item>
        <Form.Item name="salary" label="Salary" rules={[{ required: true, message: 'Please enter salary' }]}>
          <InputNumber min={1} style={{ width: '100%' }} placeholder="Enter salary" />
        </Form.Item>
        <Form.Item name="currency" label="Currency">
          <Select options={toSelectOptions(CURRENCIES)} />
        </Form.Item>
        <Form.Item name="hire_date" label="Hire Date" rules={[{ required: true }]}>
          <DatePicker style={{ width: '100%' }} />
        </Form.Item>
        <Form.Item name="employment_type" label="Employment Type" rules={[{ required: true }]}>
          <Select options={EMPLOYMENT_TYPES} />
        </Form.Item>
      </Form>
    </Modal>
  )
}
