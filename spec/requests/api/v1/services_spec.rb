require "rails_helper"

RSpec.describe "Api::V1::Services", type: :request do
  let(:agency)   { create(:agency) }
  let(:admin)    { create(:user, :admin, agency: agency) }
  let(:agent)    { create(:user, agency: agency) }
  let(:supplier) { create(:supplier, agency: agency) }

  def json
    JSON.parse(response.body)
  end

  describe "GET /api/v1/suppliers/:supplier_id/services" do
    let!(:service) { create(:service, agency: agency, supplier: supplier) }

    it "returns services for the supplier" do
      token = sign_in_as(agent)
      get "/api/v1/suppliers/#{supplier.id}/services",
          headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json.length).to eq(1)
      expect(json.first["name"]).to eq(service.name)
    end

    it "only returns services belonging to the specified supplier" do
      other_supplier = create(:supplier, :transport, agency: agency)
      other_service  = create(:service, :per_vehicle, agency: agency, supplier: other_supplier)

      token = sign_in_as(agent)
      get "/api/v1/suppliers/#{supplier.id}/services",
          headers: auth_headers(token), as: :json

      ids = json.map { |s| s["id"] }
      expect(ids).not_to include(other_service.id)
    end
  end

  describe "GET /api/v1/suppliers/:supplier_id/services/:id" do
    let!(:service) { create(:service, agency: agency, supplier: supplier) }

    it "returns the service" do
      token = sign_in_as(agent)
      get "/api/v1/suppliers/#{supplier.id}/services/#{service.id}",
          headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json["id"]).to eq(service.id)
      expect(json["unit_type"]).to eq(service.unit_type)
    end
  end

  describe "POST /api/v1/suppliers/:supplier_id/services" do
    let(:valid_params) do
      {
        service: {
          name: "Half-Day Game Drive",
          description: "Morning or afternoon game drive, 4 hours",
          service_type: "transport",
          unit_type: "per_vehicle"
        }
      }
    end

    it "admin can create a service" do
      token = sign_in_as(admin)
      post "/api/v1/suppliers/#{supplier.id}/services",
           params: valid_params, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:created)
      expect(json["name"]).to eq("Half-Day Game Drive")
      expect(json["supplier_id"]).to eq(supplier.id)
    end

    it "agent cannot create a service" do
      token = sign_in_as(agent)
      post "/api/v1/suppliers/#{supplier.id}/services",
           params: valid_params, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:forbidden)
    end

    it "returns 422 with missing unit_type" do
      token = sign_in_as(admin)
      post "/api/v1/suppliers/#{supplier.id}/services",
           params: { service: { name: "Test", unit_type: "" } },
           headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/suppliers/:supplier_id/services/:id" do
    let!(:service) { create(:service, agency: agency, supplier: supplier) }

    it "admin can update a service" do
      token = sign_in_as(admin)
      patch "/api/v1/suppliers/#{supplier.id}/services/#{service.id}",
            params: { service: { name: "Updated Service Name" } },
            headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json["name"]).to eq("Updated Service Name")
    end

    it "agent cannot update a service" do
      token = sign_in_as(agent)
      patch "/api/v1/suppliers/#{supplier.id}/services/#{service.id}",
            params: { service: { name: "Updated" } },
            headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE /api/v1/suppliers/:supplier_id/services/:id" do
    let!(:service) { create(:service, agency: agency, supplier: supplier) }

    it "admin can delete a service" do
      token = sign_in_as(admin)
      delete "/api/v1/suppliers/#{supplier.id}/services/#{service.id}",
             headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:no_content)
    end

    it "agent cannot delete a service" do
      token = sign_in_as(agent)
      delete "/api/v1/suppliers/#{supplier.id}/services/#{service.id}",
             headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end
end
