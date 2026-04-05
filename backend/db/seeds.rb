require "benchmark"

# Seed script for generating 10,000 realistic employee records.
# Uses insert_all for bulk performance (~0.5s for 10k records).
#
# Usage: rails db:seed

module SeedData
  COUNTRIES = %w[USA India Germany UK Canada Australia France Japan Brazil Mexico].freeze

  DEPARTMENT_TITLES = {
    "Engineering" => [ "Software Engineer", "Senior Software Engineer", "Staff Engineer",
                       "Engineering Manager", "DevOps Engineer", "QA Engineer",
                       "Data Engineer", "Frontend Engineer", "Backend Engineer", "Mobile Engineer" ],
    "Product"     => [ "Product Manager", "Senior Product Manager", "Product Analyst", "Product Designer" ],
    "Design"      => [ "UI Designer", "UX Designer", "Senior Designer", "Design Lead", "Graphic Designer" ],
    "Marketing"   => [ "Marketing Manager", "Content Strategist", "SEO Specialist", "Growth Manager", "Brand Manager" ],
    "Sales"       => [ "Sales Representative", "Account Executive", "Sales Manager", "Business Development Rep" ],
    "HR"          => [ "HR Manager", "Recruiter", "HR Business Partner", "Compensation Analyst" ],
    "Finance"     => [ "Financial Analyst", "Accountant", "Finance Manager", "Controller" ],
    "Operations"  => [ "Operations Manager", "Project Manager", "Scrum Master", "Business Analyst" ]
  }.freeze

  DEPARTMENTS = DEPARTMENT_TITLES.keys.freeze

  SALARY_RANGES = {
    "Software Engineer" => 70_000..130_000, "Senior Software Engineer" => 120_000..180_000,
    "Staff Engineer" => 160_000..220_000, "Engineering Manager" => 140_000..200_000,
    "DevOps Engineer" => 80_000..140_000, "QA Engineer" => 60_000..110_000,
    "Data Engineer" => 90_000..150_000, "Frontend Engineer" => 70_000..130_000,
    "Backend Engineer" => 75_000..135_000, "Mobile Engineer" => 75_000..135_000,
    "Product Manager" => 100_000..170_000, "Senior Product Manager" => 130_000..190_000,
    "Product Analyst" => 70_000..110_000, "Product Designer" => 80_000..130_000,
    "UI Designer" => 60_000..100_000, "UX Designer" => 70_000..120_000,
    "Senior Designer" => 90_000..140_000, "Design Lead" => 110_000..160_000,
    "Graphic Designer" => 50_000..90_000, "Marketing Manager" => 80_000..130_000,
    "Content Strategist" => 60_000..100_000, "SEO Specialist" => 50_000..90_000,
    "Growth Manager" => 90_000..140_000, "Brand Manager" => 70_000..120_000,
    "Sales Representative" => 50_000..90_000, "Account Executive" => 70_000..130_000,
    "Sales Manager" => 90_000..150_000, "Business Development Rep" => 50_000..90_000,
    "HR Manager" => 80_000..130_000, "Recruiter" => 50_000..80_000,
    "HR Business Partner" => 70_000..110_000, "Compensation Analyst" => 65_000..100_000,
    "Financial Analyst" => 65_000..110_000, "Accountant" => 55_000..90_000,
    "Finance Manager" => 90_000..150_000, "Controller" => 100_000..160_000,
    "Operations Manager" => 80_000..130_000, "Project Manager" => 75_000..120_000,
    "Scrum Master" => 80_000..120_000, "Business Analyst" => 65_000..110_000
  }.freeze

  EMPLOYMENT_TYPES = %w[full_time part_time contract].freeze

  CURRENCIES = {
    "USA" => "USD", "India" => "INR", "Germany" => "EUR", "UK" => "GBP",
    "Canada" => "CAD", "Australia" => "AUD", "France" => "EUR",
    "Japan" => "JPY", "Brazil" => "BRL", "Mexico" => "MXN"
  }.freeze
end

class EmployeeSeeder
  TOTAL = 10_000
  BATCH_SIZE = 1_000

  def initialize
    @first_names = load_names("first_names.txt")
    @last_names = load_names("last_names.txt")
  end

  def seed!
    Rails.logger.info("[Seed] Starting seed of #{TOTAL} employees...")
    puts "Seeding #{TOTAL} employees..."

    Employee.delete_all

    time = Benchmark.realtime { insert_in_batches }

    count = Employee.count
    Rails.logger.info("[Seed] Completed: #{count} employees in #{time.round(2)}s")
    puts "Seeded #{count} employees in #{time.round(2)} seconds"
  end

  private

  def load_names(filename)
    File.readlines(Rails.root.join("db", filename), chomp: true).reject(&:blank?)
  end

  def insert_in_batches
    now = Time.current

    TOTAL.times.each_slice(BATCH_SIZE) do |batch|
      records = batch.map { |i| build_employee_record(i, now) }
      Employee.insert_all(records)
    end
  end

  def build_employee_record(index, timestamp)
    department = SeedData::DEPARTMENTS.sample
    job_title = SeedData::DEPARTMENT_TITLES[department].sample
    country = SeedData::COUNTRIES.sample
    salary_range = SeedData::SALARY_RANGES[job_title]

    first = @first_names.sample
    last = @last_names.sample

    {
      full_name: "#{first} #{last}",
      job_title: job_title,
      department: department,
      country: country,
      salary: rand(salary_range).round(2),
      currency: SeedData::CURRENCIES[country],
      email: "#{first.downcase}.#{last.downcase}.#{index}@company.com",
      hire_date: Date.today - rand(1..1825),
      employment_type: SeedData::EMPLOYMENT_TYPES.sample,
      created_at: timestamp,
      updated_at: timestamp
    }
  end
end

EmployeeSeeder.new.seed!
