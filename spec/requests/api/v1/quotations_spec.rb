require "rails_helper"

RSpec.describe "Api::V1::Quotations", type: :request do
  let(:agency)      { create(:agency) }
  let(:admin)       { create(:user, :admin, agency: agency) }
  let(:agent)       { create(:user, agency: agency) }
  let(:ops_user)    { create(:user, agency: agency, role: "operations") }
  let(:finance_user) { create(:user, agency: agency, role: "finance") }

  def json
    JSON.parse(response.body)
  end

  describe "GET /api/v1/quotations" do
    let!(:quotation) { create(:quotation, agency: agency) }

    it "returns quotations for admin" do
      token = sign_in_as(admin)
      get "/api/v1/quotations", headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:ok)
      expect(json.length).to eq(1)
      expect(json.first["quotation_number"]).to be_present
    end

    it "returns quotations for agent" do
      token = sign_in_as(agent)
      get "/api/v1/quotations", headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:ok)
    end

    it "returns quotations for operations user" do
      token = sign_in_as(ops_user)
      get "/api/v1/quotations", headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:ok)
    end

    it "does not return another agency's quotations" do
      other = create(:agency)
      other_q = Quotation.with_agency(other) { create(:quotation, agency: other) }
      token = sign_in_as(admin)
      get "/api/v1/quotations", headers: auth_headers(token), as: :json
      ids = json.map { |q| q["id"] }
      expect(ids).not_to include(other_q.id)
    end
  end

  describe "GET /api/v1/quotations/:id" do
    let!(:quotation) { create(:quotation, :with_days, agency: agency) }

    it "returns full nested detail for agent" do
      token = sign_in_as(agent)
      get "/api/v1/quotations/#{quotation.id}", headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:ok)
      expect(json["id"]).to eq(quotation.id)
      expect(json["quotation_days"]).to be_an(Array)
      expect(json["quotation_days"].length).to eq(5)
    end

    it "includes quotation_items inside each day" do
      token = sign_in_as(agent)
      get "/api/v1/quotations/#{quotation.id}", headers: auth_headers(token), as: :json
      expect(json["quotation_days"].first["quotation_items"]).to be_an(Array)
    end
  end

  describe "POST /api/v1/quotations" do
    let(:valid_params) do
      {
        quotation: {
          title: "3-Day Amboseli Safari",
          client_name: "Global Events Kenya",
          client_email: "ops@globalevents.co.ke",
          group_size: 20,
          number_of_rooms: 10,
          travel_start_date: "2025-09-01",
          travel_end_date: "2025-09-03",
          status: "draft",
          currency: "USD",
          markup_type: "percentage",
          default_markup_percentage: 20
        }
      }
    end

    it "admin can create a quotation" do
      token = sign_in_as(admin)
      post "/api/v1/quotations", params: valid_params, headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:created)
      expect(json["quotation_number"]).to match(/\AQUO-/)
      expect(json["title"]).to eq("3-Day Amboseli Safari")
    end

    it "agent can create a quotation" do
      token = sign_in_as(agent)
      post "/api/v1/quotations", params: valid_params, headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:created)
    end

    it "operations user cannot create a quotation" do
      token = sign_in_as(ops_user)
      post "/api/v1/quotations", params: valid_params, headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end

    it "finance user cannot create a quotation" do
      token = sign_in_as(finance_user)
      post "/api/v1/quotations", params: valid_params, headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end

    it "returns 422 with missing title" do
      token = sign_in_as(admin)
      post "/api/v1/quotations",
           params: { quotation: { client_name: "Test Client" } },
           headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/quotations/:id" do
    let!(:quotation) { create(:quotation, agency: agency) }

    it "admin can update status" do
      token = sign_in_as(admin)
      patch "/api/v1/quotations/#{quotation.id}",
            params: { quotation: { status: "sent" } },
            headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:ok)
      expect(json["status"]).to eq("sent")
    end

    it "agent can update a quotation" do
      token = sign_in_as(agent)
      patch "/api/v1/quotations/#{quotation.id}",
            params: { quotation: { title: "Updated Title" } },
            headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:ok)
    end

    it "operations user cannot update a quotation" do
      token = sign_in_as(ops_user)
      patch "/api/v1/quotations/#{quotation.id}",
            params: { quotation: { status: "sent" } },
            headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE /api/v1/quotations/:id" do
    let!(:quotation) { create(:quotation, agency: agency) }

    it "admin can delete a quotation" do
      token = sign_in_as(admin)
      delete "/api/v1/quotations/#{quotation.id}", headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:no_content)
    end

    it "operations user cannot delete" do
      token = sign_in_as(ops_user)
      delete "/api/v1/quotations/#{quotation.id}", headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "POST /api/v1/quotations/:id/recalculate" do
    let!(:quotation) { create(:quotation, agency: agency) }
    let!(:day)       { create(:quotation_day, agency: agency, quotation: quotation, day_number: 1) }
    let!(:item)      { create(:quotation_item, agency: agency, quotation_day: day,
                               quantity: 70, unit_cost_cents: 45_000, unit_price_cents: 51_750) }

    it "recalculates and returns updated totals" do
      token = sign_in_as(admin)
      post "/api/v1/quotations/#{quotation.id}/recalculate",
           headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json["total_cost_cents"]).to eq(70 * 45_000)
      expect(json["total_price_cents"]).to eq(70 * 51_750)
      expect(json["profit_cents"]).to eq(70 * (51_750 - 45_000))
    end

    it "operations user cannot recalculate" do
      token = sign_in_as(ops_user)
      post "/api/v1/quotations/#{quotation.id}/recalculate",
           headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end
end
