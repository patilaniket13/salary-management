module Api
  module V1
    class EmployeesController < BaseController
      before_action :set_employee, only: [ :show, :update, :destroy ]

      # GET /api/v1/employees
      def index
        paginated = EmployeeFilterService.new(params).call

        Rails.logger.info("[Employees#index] page=#{paginated.current_page} total=#{paginated.total_count}")

        render json: {
          employees: paginated.as_json,
          meta: pagination_meta(paginated)
        }
      end

      # GET /api/v1/employees/:id
      def show
        render json: @employee
      end

      # POST /api/v1/employees
      def create
        employee = Employee.new(employee_params)

        if employee.save
          Rails.logger.info("[Employees#create] Created employee id=#{employee.id}")
          render json: employee, status: :created
        else
          render_validation_errors(employee)
        end
      end

      # PATCH/PUT /api/v1/employees/:id
      def update
        if @employee.update(employee_params)
          Rails.logger.info("[Employees#update] Updated employee id=#{@employee.id}")
          render json: @employee
        else
          render_validation_errors(@employee)
        end
      end

      # DELETE /api/v1/employees/:id
      def destroy
        @employee.destroy!
        Rails.logger.info("[Employees#destroy] Deleted employee id=#{params[:id]}")
        head :no_content
      end

      private

      def set_employee
        @employee = Employee.find(params[:id])
      end

      def employee_params
        params.require(:employee).permit(
          :full_name, :job_title, :department, :country,
          :salary, :currency, :email, :hire_date, :employment_type
        )
      end

      def pagination_meta(paginated)
        {
          current_page: paginated.current_page,
          total_pages: paginated.total_pages,
          total_count: paginated.total_count,
          per_page: paginated.limit_value
        }
      end
    end
  end
end
