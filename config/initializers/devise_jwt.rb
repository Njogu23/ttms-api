# config/initializers/devise_jwt.rb
Devise.setup do |config|
    config.jwt do |jwt|
      jwt.secret = Rails.application.credentials.devise_jwt_secret_key!
      
      # Dispatch JWT token on login
      jwt.dispatch_requests = [
        ['POST', %r{^/api/v1/auth/login$}]
      ]
      
      # Revoke JWT token on logout
      jwt.revocation_requests = [
        ['DELETE', %r{^/api/v1/auth/logout$}]
      ]
      
      # Token expiration time
      jwt.expiration_time = 24.hours.to_i
    end
  end

