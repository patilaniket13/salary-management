require "rails_helper"

RSpec.describe "Api::V1::SalaryInsights", type: :request do
  before do
    create(:employee, country: "USA", job_title: "Engineer", salary: 100_000, department: "Engineering")
    create(:employee, country: "USA", job_title: "Engineer", salary: 120_000, department: "Engineering")
    create(:employee, country: "USA", job_title: "Designer", salary: 90_000, department: "Design")
    create(:employee, country: "India", job_title: "Engineer", salary: 50_000, department: "Engineering")
    create(:employee, country: "India", job_title: "Manager", salary: 70_000, department: "Management")
  end

  describe "GET /api/v1/salary_insights/by_country" do
    it "returns salary stats grouped by country" do
      get "/api/v1/salary_insights/by_country"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json.length).to eq(2)
      usa = json.find { |c| c["country"] == "USA" }
      expect(usa["min_salary"].to_f).to eq(90_000.0)
      expect(usa["max_salary"].to_f).to eq(120_000.0)
      expect(usa["employee_count"]).to eq(3)
    end

    it "includes avg_salary in response" do
      get "/api/v1/salary_insights/by_country"
      json = JSON.parse(response.body)
      usa = json.find { |c| c["country"] == "USA" }
      expect(usa).to have_key("avg_salary")
      expect(usa["avg_salary"].to_f).to be > 0
    end

    it "returns empty array when no employees exist" do
      Employee.delete_all
      get "/api/v1/salary_insights/by_country"
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to be_empty
    end
  end

  describe "GET /api/v1/salary_insights/by_title" do
    it "returns salary stats by job title for a country" do
      get "/api/v1/salary_insights/by_title", params: { country: "USA" }
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      engineer = json.find { |t| t["job_title"] == "Engineer" }
      expect(engineer["avg_salary"].to_f).to eq(110_000.0)
      expect(engineer["employee_count"]).to eq(2)
    end

    it "returns 400 without country param" do
      get "/api/v1/salary_insights/by_title"
      expect(response).to have_http_status(:bad_request)
      json = JSON.parse(response.body)
      expect(json["error"]).to be_present
    end

    it "returns empty array for country with no employees" do
      get "/api/v1/salary_insights/by_title", params: { country: "Antarctica" }
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to be_empty
    end

    it "does not leak data from other countries" do
      get "/api/v1/salary_insights/by_title", params: { country: "India" }
      json = JSON.parse(response.body)
      titles = json.map { |t| t["job_title"] }
      expect(titles).not_to include("Designer")
    end
  end

  describe "GET /api/v1/salary_insights/summary" do
    it "returns organization-wide summary" do
      get "/api/v1/salary_insights/summary"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)

      expect(json["total_employees"]).to eq(5)
      expect(json["total_countries"]).to eq(2)
      expect(json["total_departments"]).to eq(3)
      expect(json["min_salary"].to_f).to eq(50_000.0)
      expect(json["max_salary"].to_f).to eq(120_000.0)
    end

    it "includes average salary" do
      get "/api/v1/salary_insights/summary"
      json = JSON.parse(response.body)
      expect(json["avg_salary"].to_f).to be > 0
    end

    it "handles empty database" do
      Employee.delete_all
      get "/api/v1/salary_insights/summary"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["total_employees"]).to eq(0)
    end
  end
end
