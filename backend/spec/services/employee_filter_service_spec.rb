require "rails_helper"

RSpec.describe EmployeeFilterService do
  before do
    create(:employee, full_name: "Alice Smith", country: "USA", job_title: "Engineer")
    create(:employee, full_name: "Bob Jones", country: "USA", job_title: "Designer")
    create(:employee, full_name: "Charlie Brown", country: "India", job_title: "Engineer")
  end

  describe "#call" do
    it "returns all employees when no filters applied" do
      result = described_class.new({}).call
      expect(result.total_count).to eq(3)
    end

    it "filters by country" do
      result = described_class.new({ country: "USA" }).call
      expect(result.total_count).to eq(2)
    end

    it "filters by job_title" do
      result = described_class.new({ job_title: "Engineer" }).call
      expect(result.total_count).to eq(2)
    end

    it "searches by name" do
      result = described_class.new({ search: "Alice" }).call
      expect(result.total_count).to eq(1)
      expect(result.first.full_name).to eq("Alice Smith")
    end

    it "combines multiple filters" do
      result = described_class.new({ country: "USA", job_title: "Engineer" }).call
      expect(result.total_count).to eq(1)
      expect(result.first.full_name).to eq("Alice Smith")
    end

    it "paginates results with custom per_page" do
      result = described_class.new({ per_page: 2, page: 1 }).call
      expect(result.size).to eq(2)
      expect(result.total_pages).to eq(2)
    end

    it "returns correct second page" do
      result = described_class.new({ per_page: 2, page: 2 }).call
      expect(result.size).to eq(1)
    end

    it "returns sorted by most recent first" do
      result = described_class.new({}).call
      created_dates = result.map(&:created_at)
      expect(created_dates).to eq(created_dates.sort.reverse)
    end

    it "returns empty when no filters match" do
      result = described_class.new({ country: "Antarctica" }).call
      expect(result.total_count).to eq(0)
    end

    it "ignores blank filter values" do
      result = described_class.new({ country: "", job_title: "", search: "" }).call
      expect(result.total_count).to eq(3)
    end

    it "defaults to 20 per page" do
      result = described_class.new({}).call
      expect(result.limit_value).to eq(20)
    end
  end
end
