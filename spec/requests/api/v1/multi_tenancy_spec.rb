# spec/requests/api/v1/multi_tenancy_spec.rb
require 'rails_helper'

RSpec.describe "Multi-tenancy isolation", type: :request do
  let(:agency_a) { create(:agency, name: 'Acme Safaris',  subdomain: 'acme') }
  let(:agency_b) { create(:agency, name: 'Bora Travels',  subdomain: 'bora') }

  let(:admin_a) { create(:user, agency: agency_a, role: 'admin') }
  let(:admin_b) { create(:user, agency: agency_b, role: 'admin') }

  def json
    JSON.parse(response.body)
  end

  describe "Agency settings endpoint" do
    it "returns Agency A's data to Agency A's admin" do
      token = sign_in_as(admin_a)
      # No ID needed — agencies#show always returns current_agency
      get '/api/v1/agencies', headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json['subdomain']).to eq('acme')
    end

    it "returns Agency B's data to Agency B's admin" do
      token = sign_in_as(admin_b)
      get '/api/v1/agencies', headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json['subdomain']).to eq('bora')
    end

    it "Agency A's token cannot see Agency B's subdomain" do
      token = sign_in_as(admin_a)
      get '/api/v1/agencies', headers: auth_headers(token), as: :json

      expect(json['subdomain']).not_to eq('bora')
    end
  end

  describe "User data isolation" do
    let!(:user_in_a) { create(:user, agency: agency_a, email: 'staff@acme.com') }
    let!(:user_in_b) { create(:user, agency: agency_b, email: 'staff@bora.com') }

    it "Agency A's admin only sees Agency A's user count" do
      token = sign_in_as(admin_a)
      get '/api/v1/agencies', headers: auth_headers(token), as: :json

      # Agency A has admin_a + user_in_a = 2 users
      expect(json['user_count']).to eq(2)
    end
  end
end
