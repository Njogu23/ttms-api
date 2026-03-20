require "rails_helper"

RSpec.describe "Api::V1::Rates", type: :request do
  let(:agency)   { create(:agency) }
  let(:admin)    { create(:user, :admin, agency: agency) }
  let(:agent)    { create(:user, agency: agency) }
  let(:supplier) { create(:supplier, agency: agency) }
  let(:service)  { create(:service, agency: agency, supplier: supplier) }

  def json
    JSON.parse(response.body)
  end

  def rates_path
    "/api/v1/suppliers/#{supplier.id}/services/#{service.id}/rates"
  end

  def rate_path(rate)
    "#{rates_path}/#{rate.id}"
  end

  describe "GET /api/v1/suppliers/:supplier_id/services/:service_id/rates" do
    let!(:rate) { create(:rate, agency: agency, service: service) }

    it "returns rates for the service" do
      token = sign_in_as(agent)
      get rates_path, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json.length).to eq(1)
      expect(json.first["amount_cents"]).to eq(rate.amount_cents)
    end

    it "only returns rates for the specified service" do
      other_service = create(:service, :park_entry, agency: agency, supplier: supplier)
      other_rate    = create(:rate, :park_fee, agency: agency, service: other_service)

      token = sign_in_as(agent)
      get rates_path, headers: auth_headers(token), as: :json

      ids = json.map { |r| r["id"] }
      expect(ids).not_to include(other_rate.id)
    end
  end

  describe "GET /api/v1/suppliers/:supplier_id/services/:service_id/rates/:id" do
    let!(:rate) { create(:rate, agency: agency, service: service) }

    it "returns the rate" do
      token = sign_in_as(agent)
      get rate_path(rate), headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json["id"]).to eq(rate.id)
      expect(json["currency"]).to eq(rate.currency)
      expect(json["resident"]).to eq(false)
    end
  end

  describe "POST /api/v1/suppliers/:supplier_id/services/:service_id/rates" do
    let(:valid_params) do
      {
        rate: {
          amount_cents: 80_000,
          currency: "USD",
          season_name: "peak",
          valid_from: "2025-07-01",
          valid_to: "2025-10-31",
          pax_tier_min: 1,
          pax_tier_max: 4,
          resident: false
        }
      }
    end

    it "admin can create a rate" do
      token = sign_in_as(admin)
      post rates_path, params: valid_params, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:created)
      expect(json["amount_cents"]).to eq(80_000)
      expect(json["season_name"]).to eq("peak")
      expect(json["amount"]).to eq(800.0)
    end

    it "agent cannot create a rate" do
      token = sign_in_as(agent)
      post rates_path, params: valid_params, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:forbidden)
    end

    it "returns 422 with missing amount_cents" do
      token = sign_in_as(admin)
      post rates_path,
           params: { rate: { currency: "USD" } },
           headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/suppliers/:supplier_id/services/:service_id/rates/:id" do
    let!(:rate) { create(:rate, agency: agency, service: service) }

    it "admin can update a rate" do
      token = sign_in_as(admin)
      patch rate_path(rate),
            params: { rate: { amount_cents: 55_000, season_name: "shoulder" } },
            headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json["amount_cents"]).to eq(55_000)
      expect(json["season_name"]).to eq("shoulder")
    end

    it "agent cannot update a rate" do
      token = sign_in_as(agent)
      patch rate_path(rate),
            params: { rate: { amount_cents: 55_000 } },
            headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE /api/v1/suppliers/:supplier_id/services/:service_id/rates/:id" do
    let!(:rate) { create(:rate, agency: agency, service: service) }

    it "admin can delete a rate" do
      token = sign_in_as(admin)
      delete rate_path(rate), headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:no_content)
    end

    it "agent cannot delete a rate" do
      token = sign_in_as(agent)
      delete rate_path(rate), headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end
end
