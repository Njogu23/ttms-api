# spec/requests/api/v1/health_spec.rb
require 'rails_helper'

RSpec.describe "GET /api/v1/health", type: :request do
  context "when unauthenticated" do
    it "returns ok status" do
      get '/api/v1/health', as: :json

      expect(response).to have_http_status(:ok)
      expect(json['status']).to eq('ok')
      expect(json['version']).to eq('v1')
    end

    it "shows not authenticated" do
      get '/api/v1/health', as: :json

      expect(json['authenticated']).to be false
      expect(json['agency']).to be_nil
    end

    it "reports database connected" do
      get '/api/v1/health', as: :json

      expect(json['database']).to eq('connected')
    end
  end

  context "when authenticated" do
    let(:agency) { create(:agency) }
    let(:user)   { create(:user, agency: agency) }

    it "shows authenticated and agency context" do
      token = sign_in_as(user)
      get '/api/v1/health', headers: auth_headers(token), as: :json

      expect(json['authenticated']).to be true
      expect(json['agency']).to eq(agency.subdomain)
    end
  end

  # Helper to parse JSON response
  def json
    JSON.parse(response.body)
  end
end
