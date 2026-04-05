module Api
  module V1
    class BaseController < ApplicationController
      rescue_from StandardError, with: :internal_server_error
      rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
      rescue_from ActiveRecord::StatementInvalid, with: :internal_server_error
      rescue_from ActionController::ParameterMissing, with: :bad_request

      private

      def record_not_found(exception)
        Rails.logger.warn("[404] #{exception.message}")
        render json: { error: exception.message }, status: :not_found
      end

      def bad_request(exception)
        Rails.logger.warn("[400] #{exception.message}")
        render json: { error: exception.message }, status: :bad_request
      end

      def render_validation_errors(record)
        Rails.logger.info("[422] Validation failed: #{record.errors.full_messages.join(', ')}")
        render json: { errors: record.errors.full_messages }, status: :unprocessable_entity
      end

      def internal_server_error(exception)
        Rails.logger.error("[500] #{exception.class}: #{exception.message}")
        Rails.logger.error(exception.backtrace&.first(10)&.join("\n"))
        render json: { error: "Internal server error" }, status: :internal_server_error
      end
    end
  end
end
