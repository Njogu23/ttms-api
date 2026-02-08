# config/routes.rb
require "sidekiq/web"

Rails.application.routes.draw do
  devise_for :users
 resources :agencies
  # Mount Sidekiq web UI (development only for now)
  mount Sidekiq::Web => "/sidekiq" if Rails.env.development?

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.

  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
