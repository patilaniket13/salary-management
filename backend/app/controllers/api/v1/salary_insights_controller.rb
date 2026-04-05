module Api
  module V1
    class SalaryInsightsController < BaseController
      # GET /api/v1/salary_insights/by_country
      def by_country
        Rails.logger.info("[SalaryInsights#by_country] Fetching country-level stats")
        render json: insights_service.stats_by_country
      end

      # GET /api/v1/salary_insights/by_title?country=USA
      def by_title
        country = params.require(:country)

        Rails.logger.info("[SalaryInsights#by_title] country=#{country}")
        render json: insights_service.stats_by_title_in_country(country)
      end

      # GET /api/v1/salary_insights/summary
      def summary
        Rails.logger.info("[SalaryInsights#summary] Fetching org summary")
        render json: insights_service.organization_summary
      end

      private

      def insights_service
        @insights_service ||= SalaryInsightsService.new
      end
    end
  end
end
