require "rails_helper"

RSpec.describe SalaryInsightsService do
  subject(:service) { described_class.new }

  before do
    create(:employee, country: "USA", job_title: "Engineer", salary: 100_000, department: "Engineering")
    create(:employee, country: "USA", job_title: "Engineer", salary: 120_000, department: "Engineering")
    create(:employee, country: "USA", job_title: "Designer", salary: 90_000, department: "Design")
    create(:employee, country: "India", job_title: "Engineer", salary: 50_000, department: "Engineering")
    create(:employee, country: "India", job_title: "Manager", salary: 70_000, department: "Management")
  end

  describe "#stats_by_country" do
    it "returns salary stats grouped by country" do
      stats = service.stats_by_country
      expect(stats.length).to eq(2)

      usa = stats.find { |s| s["country"] == "USA" }
      expect(usa["min_salary"].to_f).to eq(90_000.0)
      expect(usa["max_salary"].to_f).to eq(120_000.0)
      expect(usa["employee_count"]).to eq(3)
    end

    it "calculates correct average per country" do
      stats = service.stats_by_country
      usa = stats.find { |s| s["country"] == "USA" }
      expected_avg = (100_000 + 120_000 + 90_000) / 3.0
      expect(usa["avg_salary"].to_f).to be_within(0.01).of(expected_avg)
    end

    it "returns results ordered alphabetically by country" do
      stats = service.stats_by_country
      countries = stats.map { |s| s["country"] }
      expect(countries).to eq(countries.sort)
    end

    it "returns empty array when no employees exist" do
      Employee.delete_all
      expect(service.stats_by_country).to be_empty
    end
  end

  describe "#stats_by_title_in_country" do
    it "returns salary stats by job title for a given country" do
      stats = service.stats_by_title_in_country("USA")
      engineer = stats.find { |s| s["job_title"] == "Engineer" }

      expect(engineer["avg_salary"].to_f).to eq(110_000.0)
      expect(engineer["min_salary"].to_f).to eq(100_000.0)
      expect(engineer["max_salary"].to_f).to eq(120_000.0)
      expect(engineer["employee_count"]).to eq(2)
    end

    it "includes all job titles for the country" do
      stats = service.stats_by_title_in_country("USA")
      titles = stats.map { |s| s["job_title"] }
      expect(titles).to contain_exactly("Designer", "Engineer")
    end

    it "returns empty array for country with no employees" do
      stats = service.stats_by_title_in_country("Antarctica")
      expect(stats).to be_empty
    end

    it "does not include titles from other countries" do
      stats = service.stats_by_title_in_country("USA")
      titles = stats.map { |s| s["job_title"] }
      expect(titles).not_to include("Manager")
    end
  end

  describe "#organization_summary" do
    it "returns correct total employees" do
      expect(service.organization_summary[:total_employees]).to eq(5)
    end

    it "returns correct salary range" do
      summary = service.organization_summary
      expect(summary[:min_salary].to_f).to eq(50_000.0)
      expect(summary[:max_salary].to_f).to eq(120_000.0)
    end

    it "returns correct distinct counts" do
      summary = service.organization_summary
      expect(summary[:total_countries]).to eq(2)
      expect(summary[:total_departments]).to eq(3)
    end

    it "calculates correct average salary" do
      expected_avg = (100_000 + 120_000 + 90_000 + 50_000 + 70_000) / 5.0
      expect(service.organization_summary[:avg_salary].to_f).to eq(expected_avg)
    end

    it "handles empty database gracefully" do
      Employee.delete_all
      summary = service.organization_summary
      expect(summary[:total_employees]).to eq(0)
      expect(summary[:avg_salary]).to be_nil
      expect(summary[:min_salary]).to be_nil
      expect(summary[:max_salary]).to be_nil
    end
  end

  describe "with custom scope" do
    it "respects the provided scope for summary" do
      usa_service = described_class.new(Employee.by_country("USA"))
      summary = usa_service.organization_summary
      expect(summary[:total_employees]).to eq(3)
      expect(summary[:total_countries]).to eq(1)
    end

    it "respects the provided scope for stats_by_country" do
      eng_service = described_class.new(Employee.by_job_title("Engineer"))
      stats = eng_service.stats_by_country
      usa = stats.find { |s| s["country"] == "USA" }
      expect(usa["employee_count"]).to eq(2)
    end
  end
end
