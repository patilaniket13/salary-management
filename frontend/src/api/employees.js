import client from './client'

export const getEmployees = (params = {}) =>
  client.get('/employees', { params })

export const getEmployee = (id) =>
  client.get(`/employees/${id}`)

export const createEmployee = (data) =>
  client.post('/employees', { employee: data })

export const updateEmployee = (id, data) =>
  client.put(`/employees/${id}`, { employee: data })

export const deleteEmployee = (id) =>
  client.delete(`/employees/${id}`)

export const getSalaryByCountry = () =>
  client.get('/salary_insights/by_country')

export const getSalaryByTitle = (country) =>
  client.get('/salary_insights/by_title', { params: { country } })

export const getOrgSummary = () =>
  client.get('/salary_insights/summary')
