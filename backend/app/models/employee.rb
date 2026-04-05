class Employee < ApplicationRecord
  include EmployeeValidatable
  include EmployeeSearchable
end
