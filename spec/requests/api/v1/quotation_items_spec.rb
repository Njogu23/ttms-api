require "rails_helper"

RSpec.describe "Api::V1::QuotationItems", type: :request do
  let(:agency)    { create(:agency) }
  let(:admin)     { create(:user, :admin, agency: agency) }
  let(:agent)     { create(:user, agency: agency) }
  let(:ops_user)  { create(:user, agency: agency, role: "operations") }
  let(:quotation) { create(:quotation, agency: agency) }
  let(:day)       { create(:quotation_day, agency: agency, quotation: quotation, day_number: 1) }

  def json
    JSON.parse(response.body)
  end

  def items_path
    "/api/v1/quotations/#{quotation.id}/quotation_days/#{day.id}/quotation_items"
  end

  def item_path(item)
    "#{items_path}/#{item.id}"
  end

  describe "GET .../quotation_items" do
    let!(:item) { create(:quotation_item, agency: agency, quotation_day: day) }

    it "returns items for the day" do
      token = sign_in_as(agent)
      get items_path, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json.length).to eq(1)
      expect(json.first["name"]).to eq(item.name)
    end

    it "only returns items for the specified day" do
      day2       = create(:quotation_day, agency: agency, quotation: quotation, day_number: 2)
      other_item = create(:quotation_item, :game_drive, agency: agency, quotation_day: day2)

      token = sign_in_as(agent)
      get items_path, headers: auth_headers(token), as: :json

      ids = json.map { |i| i["id"] }
      expect(ids).not_to include(other_item.id)
    end
  end

  describe "POST .../quotation_items" do
    let(:valid_params) do
      {
        quotation_item: {
          name: "Masai Mara Non-Resident Park Fee",
          description: "KWS adult entry",
          unit_type: "per_person",
          quantity: 70,
          unit_cost_cents: 8_000,
          unit_price_cents: 9_200,
          position: 1
        }
      }
    end

    it "admin can create an item" do
      token = sign_in_as(admin)
      post items_path, params: valid_params, headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:created)
      expect(json["name"]).to eq("Masai Mara Non-Resident Park Fee")
      expect(json["total_cost_cents"]).to eq(70 * 8_000)
      expect(json["total_price_cents"]).to eq(70 * 9_200)
    end

    it "returns computed totals in cents and decimal" do
      token = sign_in_as(admin)
      post items_path, params: valid_params, headers: auth_headers(token), as: :json

      expect(json["total_cost"]).to eq((70 * 8_000) / 100.0)
      expect(json["total_price"]).to eq((70 * 9_200) / 100.0)
    end

    it "agent can create an item" do
      token = sign_in_as(agent)
      post items_path, params: valid_params, headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:created)
    end

    it "operations user cannot create an item" do
      token = sign_in_as(ops_user)
      post items_path, params: valid_params, headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end

    it "creates item and updates quotation totals automatically" do
      token = sign_in_as(admin)
      post items_path, params: valid_params, headers: auth_headers(token), as: :json

      quotation.reload
      expect(quotation.total_cost_cents).to be > 0
    end

    it "returns 422 with missing name" do
      token = sign_in_as(admin)
      post items_path,
           params: { quotation_item: { quantity: 5, unit_cost_cents: 1000, unit_price_cents: 1200 } },
           headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH .../quotation_items/:id" do
    let!(:item) { create(:quotation_item, agency: agency, quotation_day: day,
                          quantity: 70, unit_cost_cents: 45_000, unit_price_cents: 51_750) }

    it "admin can update an item" do
      token = sign_in_as(admin)
      patch item_path(item),
            params: { quotation_item: { quantity: 60 } },
            headers: auth_headers(token), as: :json

      expect(response).to have_http_status(:ok)
      expect(json["quantity"]).to eq(60)
      expect(json["total_cost_cents"]).to eq(60 * 45_000)
    end

    it "operations user cannot update an item" do
      token = sign_in_as(ops_user)
      patch item_path(item),
            params: { quotation_item: { quantity: 60 } },
            headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE .../quotation_items/:id" do
    let!(:item) { create(:quotation_item, agency: agency, quotation_day: day) }

    it "admin can delete an item" do
      token = sign_in_as(admin)
      delete item_path(item), headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:no_content)
    end

    it "operations user cannot delete" do
      token = sign_in_as(ops_user)
      delete item_path(item), headers: auth_headers(token), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end
end
