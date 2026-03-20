# spec/requests/api/v1/auth_spec.rb
require 'rails_helper'

RSpec.describe "Authentication Flow", type: :request do
  let(:agency) { create(:agency) }

  def json
    JSON.parse(response.body)
  end

  # ─── SIGNUP ────────────────────────────────────────────────────────────────
  describe "POST /api/v1/auth/signup" do
    let(:valid_params) do
      {
        user: {
          email: 'newagent@acme.com',
          password: 'Password1!',
          password_confirmation: 'Password1!',
          first_name: 'Jane',
          last_name: 'Doe'
        }
      }
    end

    it "creates a user and returns a JWT token" do
      post '/api/v1/auth/signup', params: valid_params, headers: { "X-Agency-Subdomain" => agency.subdomain }, as: :json
       puts "\n>>> SIGNUP RESPONSE: #{response.body}\n"
      expect(response).to have_http_status(:created)
      expect(response.headers['Authorization']).to be_present
    end

    it "returns user data in response" do
      post '/api/v1/auth/signup', params: valid_params, headers: { "X-Agency-Subdomain" => agency.subdomain }, as: :json

      expect(json['user']['email']).to eq('newagent@acme.com')
    end

    it "fails with missing fields" do
      post '/api/v1/auth/signup', params: { user: { email: '' } }, headers: { "X-Agency-Subdomain" => agency.subdomain }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "fails if email already taken within the same agency" do
      create(:user, email: 'newagent@acme.com', agency: agency)
      post '/api/v1/auth/signup', params: valid_params, headers: { "X-Agency-Subdomain" => agency.subdomain }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  # ─── LOGIN ─────────────────────────────────────────────────────────────────
  describe "POST /api/v1/auth/login" do
    let!(:user) { create(:user, agency: agency, password: 'Password1!', password_confirmation: 'Password1!') }

    it "returns a JWT token on success" do
      post '/api/v1/auth/login', params: {
        user: { email: user.email, password: 'Password1!' }
      }, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.headers['Authorization']).to be_present
    end

    it "fails with wrong password" do
      post '/api/v1/auth/login', params: {
        user: { email: user.email, password: 'wrongpassword' }
      }, as: :json

      expect(response).to have_http_status(:unauthorized)
    end

    it "fails with unknown email" do
      post '/api/v1/auth/login', params: {
        user: { email: 'ghost@nowhere.com', password: 'Password1!' }
      }, as: :json

      expect(response).to have_http_status(:unauthorized)
    end
  end

  # ─── PROTECTED ROUTE ───────────────────────────────────────────────────────
  describe "Accessing a protected route" do
    let!(:user) { create(:user, agency: agency) }

    it "allows access with valid token" do
      token = sign_in_as(user)
      get '/api/v1/health', headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json['authenticated']).to be true
    end

    it "denies access without token" do
      # Use health endpoint — it shows authenticated: false rather than 401
      get '/api/v1/health', as: :json

      expect(json['authenticated']).to be false
    end

    it "denies access with a tampered token" do
      get '/api/v1/health', headers: auth_headers('Bearer tampered.token.here'), as: :json

      expect(json['authenticated']).to be false
    end
  end

  # ─── LOGOUT ────────────────────────────────────────────────────────────────
  describe "DELETE /api/v1/auth/logout" do
    let!(:user) { create(:user, agency: agency) }

    it "revokes the token so it can't be reused" do
      token = sign_in_as(user)

      delete '/api/v1/auth/logout', headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:ok)

      # Revoked token should be rejected on a protected route
      get '/api/v1/health', headers: auth_headers(token), as: :json
      expect(json['authenticated']).to be false
    end
  end
end
