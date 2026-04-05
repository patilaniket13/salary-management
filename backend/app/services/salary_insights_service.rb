# Encapsulates all salary analytics business logic.
# Keeps the Employee model lean (SRP) and makes insights testable in isolation.
class SalaryInsightsService
  def initialize(scope = Employee.all)
    @scope = scope
  end

  # Returns salary statistics (min, max, avg, count) grouped by country.
  def stats_by_country
    @scope
      .select(aggregate_columns(:country))
      .group(:country)
      .order(:country)
      .map { |record| format_country_stats(record) }
  end

  # Returns salary statistics by job title within a specific country.
  def stats_by_title_in_country(country)
    @scope
      .by_country(country)
      .select(aggregate_columns(:job_title))
      .group(:job_title)
      .order(:job_title)
      .map { |record| format_title_stats(record) }
  end

  # Returns organization-wide summary metrics.
  def organization_summary
    {
      total_employees: @scope.count,
      avg_salary: @scope.average(:salary)&.round(2),
      min_salary: @scope.minimum(:salary),
      max_salary: @scope.maximum(:salary),
      total_countries: @scope.distinct.count(:country),
      total_job_titles: @scope.distinct.count(:job_title),
      total_departments: @scope.distinct.count(:department)
    }
  end

  private

  def aggregate_columns(group_column)
    [
      "#{group_column}",
      "MIN(salary) AS min_salary",
      "MAX(salary) AS max_salary",
      "ROUND(AVG(salary), 2) AS avg_salary",
      "COUNT(*) AS employee_count"
    ].join(", ")
  end

  def format_country_stats(record)
    {
      "country" => record.country,
      "min_salary" => record[:min_salary],
      "max_salary" => record[:max_salary],
      "avg_salary" => record[:avg_salary],
      "employee_count" => record[:employee_count]
    }
  end

  def format_title_stats(record)
    {
      "job_title" => record.job_title,
      "avg_salary" => record[:avg_salary],
      "min_salary" => record[:min_salary],
      "max_salary" => record[:max_salary],
      "employee_count" => record[:employee_count]
    }
  end
end
