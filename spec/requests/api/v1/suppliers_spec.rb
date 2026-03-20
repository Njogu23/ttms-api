require "rails_helper"

RSpec.describe "Api::V1::Suppliers", type: :request do
  let(:agency) { create(:agency) }
  let(:admin)  { create(:user, :admin, agency: agency) }
  let(:agent)  { create(:user, agency: agency) }

  def json
    JSON.parse(response.body)
  end

  describe "GET /api/v1/suppliers" do
    let!(:supplier) { create(:supplier, agency: agency) }

    it "returns suppliers for authenticated user" do
      token = sign_in_as(agent)
      get "/api/v1/suppliers", headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json.length).to eq(1)
      expect(json.first["name"]).to eq(supplier.name)
    end

    it "requires authentication" do
      get "/api/v1/suppliers", as: :json
      expect(response).to have_http_status(:unauthorized)
    end

    it "does not return suppliers from another agency" do
      other_agency   = create(:agency)
      other_supplier = create(:supplier, agency: other_agency)

      token = sign_in_as(agent)
      get "/api/v1/suppliers", headers: auth_headers(token), as: :json

      ids = json.map { |s| s["id"] }
      expect(ids).not_to include(other_supplier.id)
    end
  end

  describe "GET /api/v1/suppliers/:id" do
    let!(:supplier) { create(:supplier, agency: agency) }

    it "returns the supplier" do
      token = sign_in_as(agent)
      get "/api/v1/suppliers/#{supplier.id}", headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json["id"]).to eq(supplier.id)
      expect(json["supplier_type"]).to eq(supplier.supplier_type)
    end

    it "returns 404 for another agency's supplier" do
      other_supplier = create(:supplier, agency: create(:agency))
      token = sign_in_as(agent)
      get "/api/v1/suppliers/#{other_supplier.id}", headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/v1/suppliers" do
    let(:valid_params) do
      {
        supplier: {
          name: "Governors' Camp",
          supplier_type: "accommodation",
          contact_email: "res@governorscamp.com",
          location: "Maasai Mara, Kenya"
        }
      }
    end

    it "admin can create a supplier" do
      token = sign_in_as(admin)
      post "/api/v1/suppliers", params: valid_params, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:created)
      expect(json["name"]).to eq("Governors' Camp")
      expect(json["supplier_type"]).to eq("accommodation")
    end

    it "agent cannot create a supplier" do
      token = sign_in_as(agent)
      post "/api/v1/suppliers", params: valid_params, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:forbidden)
    end

    it "returns 422 with invalid params" do
      token = sign_in_as(admin)
      post "/api/v1/suppliers",
           params: { supplier: { name: "", supplier_type: "accommodation" } },
           headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json["errors"]).to be_present
    end
  end

  describe "PATCH /api/v1/suppliers/:id" do
    let!(:supplier) { create(:supplier, agency: agency) }

    it "admin can update a supplier" do
      token = sign_in_as(admin)
      patch "/api/v1/suppliers/#{supplier.id}",
            params: { supplier: { name: "Sarova Shaba" } },
            headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json["name"]).to eq("Sarova Shaba")
    end

    it "agent cannot update a supplier" do
      token = sign_in_as(agent)
      patch "/api/v1/suppliers/#{supplier.id}",
            params: { supplier: { name: "Sarova Shaba" } },
            headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE /api/v1/suppliers/:id" do
    let!(:supplier) { create(:supplier, agency: agency) }

    it "admin can delete a supplier" do
      token = sign_in_as(admin)
      delete "/api/v1/suppliers/#{supplier.id}", headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:no_content)
    end

    it "agent cannot delete a supplier" do
      token = sign_in_as(agent)
      delete "/api/v1/suppliers/#{supplier.id}", headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end
end
