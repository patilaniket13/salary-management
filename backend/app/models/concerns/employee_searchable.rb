module EmployeeSearchable
  extend ActiveSupport::Concern

  included do
    scope :by_country, ->(country) { where(country: country) }
    scope :by_job_title, ->(title) { where(job_title: title) }
    scope :search_by_name, ->(query) { where("full_name LIKE ? ESCAPE '\\'", "%#{sanitize_sql_like(query)}%") }
    scope :sorted_recent, -> { order(created_at: :desc) }
  end
end
