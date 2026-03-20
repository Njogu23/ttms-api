# config/routes.rb
Rails.application.routes.draw do
  require "sidekiq/web"

  devise_for :users,
             path: "api/v1/auth",
             path_names: {
               sign_in: "login",
               sign_out: "logout",
               registration: "signup"
             },
             controllers: {
               sessions: "api/v1/auth/sessions",
               registrations: "api/v1/auth/registrations"
             }

  namespace :api do
    namespace :v1 do
      # Health check (public)
      get "health", to: "health#show"

      # Agency management (admin only - enforced via Pundit in controller)
      get "agencies", to: "agencies#show"
      patch "agencies", to: "agencies#update"

      # Suppliers → Services → Rates
      resources :suppliers do
        resources :services do
          resources :rates
        end
      end

      # Quotations → Days → Items
      resources :quotations do
        member do
          post :recalculate
        end
        resources :quotation_days do
          resources :quotation_items
        end
      end

      # Protected routes (uncomment as you build them)
      # resources :leads
      # resources :trips
    end
  end

  # Rails default health check
  get "up" => "rails/health#show", as: :rails_health_check
end
