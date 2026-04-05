Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      resources :employees
      get "salary_insights/by_country", to: "salary_insights#by_country"
      get "salary_insights/by_title", to: "salary_insights#by_title"
      get "salary_insights/summary", to: "salary_insights#summary"
    end
  end
end
