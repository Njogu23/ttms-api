require "rails_helper"

RSpec.describe "Api::V1::QuotationDays", type: :request do
  let(:agency)    { create(:agency) }
  let(:admin)     { create(:user, :admin, agency: agency) }
  let(:agent)     { create(:user, agency: agency) }
  let(:ops_user)  { create(:user, agency: agency, role: "operations") }
  let(:quotation) { create(:quotation, agency: agency, travel_start_date: Date.new(2025, 8, 1)) }

  def json
    JSON.parse(response.body)
  end

  def days_path
    "/api/v1/quotations/#{quotation.id}/quotation_days"
  end

  def day_path(day)
    "#{days_path}/#{day.id}"
  end

  describe "GET /api/v1/quotations/:quotation_id/quotation_days" do
    let!(:day) { create(:quotation_day, agency: agency, quotation: quotation, day_number: 1) }

    it "returns days with items" do
      token = sign_in_as(agent)
      get days_path, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json.length).to eq(1)
      expect(json.first["day_number"]).to eq(1)
      expect(json.first["quotation_items"]).to be_an(Array)
    end

    it "returns days in day_number order" do
      create(:quotation_day, agency: agency, quotation: quotation, day_number: 3)
      create(:quotation_day, agency: agency, quotation: quotation, day_number: 2)

      token = sign_in_as(agent)
      get days_path, headers: auth_headers(token), as: :json

      day_numbers = json.map { |d| d["day_number"] }
      expect(day_numbers).to eq([ 1, 2, 3 ])
    end
  end

  describe "POST /api/v1/quotations/:quotation_id/quotation_days" do
    let(:valid_params) do
      {
        quotation_day: {
          day_number: 1,
          title: "Arrival & Nairobi City Tour",
          description: "JKIA arrival, welcome briefing, city tour",
          position: 1
        }
      }
    end

    it "admin can create a day" do
      token = sign_in_as(admin)
      post days_path, params: valid_params, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:created)
      expect(json["day_number"]).to eq(1)
      expect(json["title"]).to eq("Arrival & Nairobi City Tour")
    end

    it "computes date from quotation start + day_number" do
      token = sign_in_as(admin)
      post days_path, params: valid_params, headers: auth_headers(token), as: :json

      expect(json["date"]).to eq("2025-08-01")
    end

    it "agent can create a day" do
      token = sign_in_as(agent)
      post days_path, params: valid_params, headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:created)
    end

    it "operations user cannot create a day" do
      token = sign_in_as(ops_user)
      post days_path, params: valid_params, headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "PATCH /api/v1/quotations/:quotation_id/quotation_days/:id" do
    let!(:day) { create(:quotation_day, agency: agency, quotation: quotation, day_number: 1) }

    it "admin can update a day" do
      token = sign_in_as(admin)
      patch day_path(day),
            params: { quotation_day: { title: "Updated Day Title" } },
            headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json["title"]).to eq("Updated Day Title")
    end
  end

  describe "DELETE /api/v1/quotations/:quotation_id/quotation_days/:id" do
    let!(:day) { create(:quotation_day, agency: agency, quotation: quotation, day_number: 1) }

    it "admin can delete a day" do
      token = sign_in_as(admin)
      delete day_path(day), headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:no_content)
    end

    it "operations user cannot delete" do
      token = sign_in_as(ops_user)
      delete day_path(day), headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end
end
