# spec/support/auth_helpers.rb
module AuthHelpers
    # Signs in a user and returns their JWT token
    def sign_in_as(user)
      post '/api/v1/auth/login', params: {
        user: { email: user.email, password: user.password }
      }, as: :json
  
      response.headers['Authorization']
    end
  
    # Sets auth header for subsequent requests
    def auth_headers(token)
      { 'Authorization' => token, 'Content-Type' => 'application/json' }
    end
  end
  
  RSpec.configure do |config|
    config.include AuthHelpers, type: :request
  end