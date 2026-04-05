# Builds a filtered, sorted, paginated employee query from request params.
# Keeps controller actions thin and filter logic reusable.
class EmployeeFilterService
  DEFAULT_PER_PAGE = 20

  def initialize(params)
    @params = params
  end

  def call
    scope = Employee.all
    scope = apply_filters(scope)
    scope = scope.sorted_recent
    paginate(scope)
  end

  private

  def apply_filters(scope)
    scope = scope.by_country(@params[:country]) if @params[:country].present?
    scope = scope.by_job_title(@params[:job_title]) if @params[:job_title].present?
    scope = scope.search_by_name(@params[:search]) if @params[:search].present?
    scope
  end

  def paginate(scope)
    scope.page(@params[:page]).per(@params[:per_page] || DEFAULT_PER_PAGE)
  end
end
