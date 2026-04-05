require "rails_helper"

RSpec.describe "API Error Handling", type: :request do
  describe "global error rescue" do
    it "returns 500 JSON for unexpected errors" do
      allow(EmployeeFilterService).to receive(:new).and_raise(StandardError, "something broke")

      get "/api/v1/employees"
      expect(response).to have_http_status(:internal_server_error)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Internal server error")
      expect(json).not_to have_key("trace")
    end

    it "returns 404 JSON for unknown routes" do
      get "/api/v1/nonexistent"
      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 for show with non-existent id" do
      get "/api/v1/employees/0"
      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json["error"]).to be_present
    end

    it "returns 400 when required param is missing" do
      get "/api/v1/salary_insights/by_title"
      expect(response).to have_http_status(:bad_request)
      json = JSON.parse(response.body)
      expect(json["error"]).to be_present
    end
  end

  describe "create with completely empty body" do
    it "returns 400 for missing employee param" do
      post "/api/v1/employees", params: {}
      expect(response).to have_http_status(:bad_request)
      json = JSON.parse(response.body)
      expect(json["error"]).to be_present
    end

    it "returns 422 for empty employee hash" do
      post "/api/v1/employees", params: { employee: { full_name: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["errors"]).to be_an(Array)
    end
  end

  describe "update non-existent employee" do
    it "returns 404 not 500" do
      patch "/api/v1/employees/999999", params: { employee: { salary: 100 } }
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "delete non-existent employee" do
    it "returns 404 not 500" do
      delete "/api/v1/employees/999999"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "service layer errors" do
    it "handles SalaryInsightsService failure gracefully" do
      allow_any_instance_of(SalaryInsightsService).to receive(:stats_by_country)
        .and_raise(ActiveRecord::StatementInvalid, "bad query")

      get "/api/v1/salary_insights/by_country"
      expect(response).to have_http_status(:internal_server_error)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Internal server error")
    end

    it "handles EmployeeFilterService failure gracefully" do
      allow(EmployeeFilterService).to receive(:new)
        .and_raise(ActiveRecord::StatementInvalid, "bad query")

      get "/api/v1/employees"
      expect(response).to have_http_status(:internal_server_error)
      json = JSON.parse(response.body)
      expect(json["error"]).to eq("Internal server error")
    end
  end
end
