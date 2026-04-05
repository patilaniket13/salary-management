require "rails_helper"

RSpec.describe Employee, type: :model do
  describe "validations" do
    subject { build(:employee) }

    # Presence validations
    it { should validate_presence_of(:full_name) }
    it { should validate_presence_of(:job_title) }
    it { should validate_presence_of(:department) }
    it { should validate_presence_of(:country) }
    it { should validate_presence_of(:salary) }
    it { should validate_presence_of(:currency) }
    it { should validate_presence_of(:email) }
    it { should validate_presence_of(:hire_date) }
    it { should validate_presence_of(:employment_type) }

    # Length validations
    it { should validate_length_of(:full_name).is_at_most(200) }

    # Numericality
    it { should validate_numericality_of(:salary).is_greater_than(0) }

    # Uniqueness
    it { should validate_uniqueness_of(:email).case_insensitive }

    # Inclusion
    it {
      should validate_inclusion_of(:employment_type)
        .in_array(%w[full_time part_time contract])
    }

    context "email format" do
      it "rejects invalid email without @" do
        employee = build(:employee, email: "not-an-email")
        expect(employee).not_to be_valid
        expect(employee.errors[:email]).to include("is invalid")
      end

      it "rejects email with spaces" do
        employee = build(:employee, email: "bad email@test.com")
        expect(employee).not_to be_valid
      end

      it "accepts valid email" do
        employee = build(:employee, email: "valid@example.com")
        expect(employee).to be_valid
      end
    end

    context "salary edge cases" do
      it "rejects zero salary" do
        employee = build(:employee, salary: 0)
        expect(employee).not_to be_valid
      end

      it "rejects negative salary" do
        employee = build(:employee, salary: -50_000)
        expect(employee).not_to be_valid
      end

      it "accepts decimal salary" do
        employee = build(:employee, salary: 75_000.50)
        expect(employee).to be_valid
      end
    end

    context "employment_type edge cases" do
      it "rejects invalid employment type" do
        employee = build(:employee, employment_type: "intern")
        expect(employee).not_to be_valid
      end

      it "rejects empty string employment type" do
        employee = build(:employee, employment_type: "")
        expect(employee).not_to be_valid
      end
    end

    context "full_name edge cases" do
      it "rejects name exceeding 200 characters" do
        employee = build(:employee, full_name: "A" * 201)
        expect(employee).not_to be_valid
      end

      it "accepts name at exactly 200 characters" do
        employee = build(:employee, full_name: "A" * 200)
        expect(employee).to be_valid
      end
    end

    context "email uniqueness" do
      it "rejects duplicate email with different case" do
        create(:employee, email: "Test@Example.com")
        duplicate = build(:employee, email: "test@example.com")
        expect(duplicate).not_to be_valid
      end
    end
  end

  describe "scopes" do
    before do
      create(:employee, country: "USA", job_title: "Engineer", salary: 100_000)
      create(:employee, country: "USA", job_title: "Engineer", salary: 120_000)
      create(:employee, country: "USA", job_title: "Designer", salary: 90_000)
      create(:employee, country: "India", job_title: "Engineer", salary: 50_000)
    end

    describe ".by_country" do
      it "filters employees by country" do
        expect(Employee.by_country("USA").count).to eq(3)
        expect(Employee.by_country("India").count).to eq(1)
      end

      it "returns empty for non-existent country" do
        expect(Employee.by_country("Antarctica").count).to eq(0)
      end
    end

    describe ".by_job_title" do
      it "filters employees by job title" do
        expect(Employee.by_job_title("Engineer").count).to eq(3)
        expect(Employee.by_job_title("Designer").count).to eq(1)
      end

      it "returns empty for non-existent title" do
        expect(Employee.by_job_title("CEO").count).to eq(0)
      end
    end

    describe ".search_by_name" do
      it "finds employees matching partial name" do
        create(:employee, full_name: "Alice Wonderland")
        expect(Employee.search_by_name("Alice").count).to eq(1)
        expect(Employee.search_by_name("wonder").count).to eq(1)
      end

      it "is case-insensitive" do
        create(:employee, full_name: "Alice Wonderland")
        expect(Employee.search_by_name("alice").count).to eq(1)
      end

      it "returns empty for no match" do
        expect(Employee.search_by_name("NonExistent").count).to eq(0)
      end

      it "handles special SQL characters safely" do
        create(:employee, full_name: "Test % User")
        expect(Employee.search_by_name("%").count).to eq(1)
      end
    end

    describe ".sorted_recent" do
      it "returns employees ordered by created_at desc" do
        Employee.delete_all
        old = create(:employee, created_at: 2.days.ago)
        recent = create(:employee, created_at: 1.hour.ago)
        result = Employee.sorted_recent
        expect(result.first).to eq(recent)
        expect(result.last).to eq(old)
      end
    end

    describe "scope chaining" do
      it "chains by_country and by_job_title" do
        result = Employee.by_country("USA").by_job_title("Engineer")
        expect(result.count).to eq(2)
      end

      it "chains all scopes together" do
        create(:employee, full_name: "Specific Person", country: "USA", job_title: "Engineer")
        result = Employee.by_country("USA").by_job_title("Engineer").search_by_name("Specific")
        expect(result.count).to eq(1)
      end
    end
  end
end
