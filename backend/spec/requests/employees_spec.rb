require "rails_helper"

RSpec.describe "Api::V1::Employees", type: :request do
  let(:valid_attributes) do
    {
      full_name: "John Doe",
      job_title: "Software Engineer",
      department: "Engineering",
      country: "USA",
      salary: 95000.00,
      currency: "USD",
      email: "john.doe@example.com",
      hire_date: "2023-01-15",
      employment_type: "full_time"
    }
  end

  let(:invalid_attributes) do
    { full_name: "", salary: -1, email: "bad" }
  end

  # --- INDEX ---
  describe "GET /api/v1/employees" do
    before { create_list(:employee, 25) }

    it "returns paginated employees with meta" do
      get "/api/v1/employees"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["employees"].length).to eq(20)
      expect(json["meta"]["total_count"]).to eq(25)
      expect(json["meta"]["total_pages"]).to eq(2)
      expect(json["meta"]["current_page"]).to eq(1)
      expect(json["meta"]["per_page"]).to eq(20)
    end

    it "returns second page" do
      get "/api/v1/employees", params: { page: 2 }
      json = JSON.parse(response.body)
      expect(json["employees"].length).to eq(5)
      expect(json["meta"]["current_page"]).to eq(2)
    end

    it "returns empty array for page beyond range" do
      get "/api/v1/employees", params: { page: 999 }
      json = JSON.parse(response.body)
      expect(json["employees"]).to be_empty
    end

    it "filters by country" do
      create(:employee, country: "TestCountry")
      get "/api/v1/employees", params: { country: "TestCountry" }
      json = JSON.parse(response.body)
      expect(json["employees"].length).to eq(1)
      expect(json["employees"][0]["country"]).to eq("TestCountry")
    end

    it "filters by job_title" do
      create(:employee, job_title: "TestTitle")
      get "/api/v1/employees", params: { job_title: "TestTitle" }
      json = JSON.parse(response.body)
      expect(json["employees"].length).to eq(1)
    end

    it "searches by name (partial match)" do
      create(:employee, full_name: "Unique SearchName")
      get "/api/v1/employees", params: { search: "SearchName" }
      json = JSON.parse(response.body)
      expect(json["employees"].length).to eq(1)
    end

    it "returns empty when search has no match" do
      get "/api/v1/employees", params: { search: "ZZZNoMatch" }
      json = JSON.parse(response.body)
      expect(json["employees"]).to be_empty
    end

    it "combines country and search filters" do
      create(:employee, full_name: "Target Person", country: "Germany")
      create(:employee, full_name: "Target Other", country: "USA")
      get "/api/v1/employees", params: { country: "Germany", search: "Target" }
      json = JSON.parse(response.body)
      expect(json["employees"].length).to eq(1)
      expect(json["employees"][0]["country"]).to eq("Germany")
    end
  end

  # --- SHOW ---
  describe "GET /api/v1/employees/:id" do
    let(:employee) { create(:employee) }

    it "returns the employee with all fields" do
      get "/api/v1/employees/#{employee.id}"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["id"]).to eq(employee.id)
      expect(json["full_name"]).to eq(employee.full_name)
      expect(json["email"]).to eq(employee.email)
      expect(json["salary"]).to be_present
    end

    it "returns 404 for non-existent employee" do
      get "/api/v1/employees/99999"
      expect(response).to have_http_status(:not_found)
      json = JSON.parse(response.body)
      expect(json["error"]).to be_present
    end
  end

  # --- CREATE ---
  describe "POST /api/v1/employees" do
    it "creates an employee with valid attributes" do
      expect {
        post "/api/v1/employees", params: { employee: valid_attributes }
      }.to change(Employee, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["full_name"]).to eq("John Doe")
      expect(json["salary"].to_f).to eq(95000.0)
    end

    it "returns 422 with validation errors for invalid attributes" do
      post "/api/v1/employees", params: { employee: invalid_attributes }
      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["errors"]).to be_an(Array)
      expect(json["errors"].length).to be > 0
    end

    it "does not create employee with duplicate email" do
      create(:employee, email: "duplicate@test.com")
      post "/api/v1/employees", params: {
        employee: valid_attributes.merge(email: "duplicate@test.com")
      }
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "does not create employee with missing required fields" do
      post "/api/v1/employees", params: { employee: { full_name: "Only Name" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  # --- UPDATE ---
  describe "PATCH /api/v1/employees/:id" do
    let(:employee) { create(:employee) }

    it "updates salary successfully" do
      patch "/api/v1/employees/#{employee.id}",
            params: { employee: { salary: 150_000 } }
      expect(response).to have_http_status(:ok)
      expect(employee.reload.salary.to_f).to eq(150_000.0)
    end

    it "updates multiple fields at once" do
      patch "/api/v1/employees/#{employee.id}",
            params: { employee: { job_title: "Senior Engineer", department: "Product" } }
      expect(response).to have_http_status(:ok)
      employee.reload
      expect(employee.job_title).to eq("Senior Engineer")
      expect(employee.department).to eq("Product")
    end

    it "returns 422 for invalid update" do
      patch "/api/v1/employees/#{employee.id}",
            params: { employee: { salary: -5 } }
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 404 for non-existent employee" do
      patch "/api/v1/employees/99999",
            params: { employee: { salary: 100_000 } }
      expect(response).to have_http_status(:not_found)
    end
  end

  # --- DELETE ---
  describe "DELETE /api/v1/employees/:id" do
    let!(:employee) { create(:employee) }

    it "deletes the employee" do
      expect {
        delete "/api/v1/employees/#{employee.id}"
      }.to change(Employee, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end

    it "returns 404 for non-existent employee" do
      delete "/api/v1/employees/99999"
      expect(response).to have_http_status(:not_found)
    end
  end
end
