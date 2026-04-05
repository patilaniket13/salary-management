module EmployeeValidatable
  extend ActiveSupport::Concern

  EMPLOYMENT_TYPES = %w[full_time part_time contract].freeze

  included do
    validates :full_name, presence: true, length: { maximum: 200 }
    validates :job_title, presence: true
    validates :department, presence: true
    validates :country, presence: true
    validates :salary, presence: true, numericality: { greater_than: 0 }
    validates :currency, presence: true
    validates :email, presence: true,
                      uniqueness: { case_sensitive: false },
                      format: { with: URI::MailTo::EMAIL_REGEXP }
    validates :hire_date, presence: true
    validates :employment_type, presence: true,
                                inclusion: { in: EMPLOYMENT_TYPES }
  end
end
