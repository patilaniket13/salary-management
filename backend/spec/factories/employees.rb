FactoryBot.define do
  factory :employee do
    full_name { Faker::Name.name }
    job_title { Faker::Job.title }
    department { %w[Engineering Product Design Marketing Sales HR Finance Operations].sample }
    country { Faker::Address.country }
    salary { Faker::Number.decimal(l_digits: 5, r_digits: 2) }
    currency { "USD" }
    sequence(:email) { |n| "employee#{n}@example.com" }
    hire_date { Faker::Date.between(from: 5.years.ago, to: Date.today) }
    employment_type { %w[full_time part_time contract].sample }
  end
end
