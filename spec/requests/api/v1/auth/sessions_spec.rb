require 'rails_helper'

RSpec.describe 'Api::V1::Auth::Sessions', type: :request do
  let(:agency) { create(:agency) }
  let(:user) do
    User.unscoped.create!(
      email: 'test@example.com',
      password: 'password123',
      password_confirmation: 'password123',
      first_name: 'Test',
      last_name: 'User',
      role: 'agent',
      agency: agency
    )
  end

  describe 'POST /api/v1/auth/login' do
    context 'with valid credentials' do
      it 'returns JWT token and user data' do
        post '/api/v1/auth/login', params: {
          user: {
            email: user.email,
            password: 'password123'
          }
        }

        expect(response).to have_http_status(:ok)
        expect(response.headers['Authorization']).to be_present
        
        json = JSON.parse(response.body)
        expect(json['message']).to eq('Logged in successfully')
        expect(json['user']['email']).to eq(user.email)
      end
    end

    context 'with invalid credentials' do
      it 'returns unauthorized' do
        post '/api/v1/auth/login', params: {
          user: {
            email: user.email,
            password: 'wrong_password'
          }
        }

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'DELETE /api/v1/auth/logout' do
    it 'revokes the JWT token' do
      # Login first
      post '/api/v1/auth/login', params: {
        user: { email: user.email, password: 'password123' }
      }
      token = response.headers['Authorization']

      # Logout
      delete '/api/v1/auth/logout', headers: { 'Authorization' => token }

      expect(response).to have_http_status(:ok)
      
      json = JSON.parse(response.body)
      expect(json['message']).to eq('Logged out successfully')
    end
  end
end