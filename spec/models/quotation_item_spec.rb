require "rails_helper"

RSpec.describe QuotationItem, type: :model do
  let(:agency)    { create(:agency) }
  let(:quotation) { create(:quotation, agency: agency) }
  let(:day)       { create(:quotation_day, agency: agency, quotation: quotation, day_number: 1) }

  around do |example|
    Current.agency = agency
    example.run
    Current.reset
  end

  describe "associations" do
    it { is_expected.to belong_to(:agency).without_validating_presence }
    it { is_expected.to belong_to(:quotation_day) }
    it { is_expected.to belong_to(:service).optional }
    it { is_expected.to belong_to(:rate).optional }
  end

  describe "validations" do
    subject { build(:quotation_item, agency: agency, quotation_day: day) }

    it { is_expected.to validate_presence_of(:name) }

    it "rejects quantity less than 1" do
      item = build(:quotation_item, agency: agency, quotation_day: day, quantity: 0)
      expect(item).not_to be_valid
    end

    it "accepts valid unit types" do
      Service::UNIT_TYPES.each do |type|
        item = build(:quotation_item, agency: agency, quotation_day: day, unit_type: type)
        expect(item).to be_valid
      end
    end

    it "rejects invalid unit_type" do
      item = build(:quotation_item, agency: agency, quotation_day: day, unit_type: "per_hour")
      expect(item).not_to be_valid
    end

    it "allows blank unit_type" do
      item = build(:quotation_item, agency: agency, quotation_day: day, unit_type: nil)
      expect(item).to be_valid
    end
  end

  describe "total computation" do
    it "computes total_cost_cents from quantity × unit_cost_cents" do
      item = create(:quotation_item, agency: agency, quotation_day: day,
                    quantity: 70, unit_cost_cents: 45_000, unit_price_cents: 51_750)
      expect(item.total_cost_cents).to eq(70 * 45_000)
    end

    it "computes total_price_cents from quantity × unit_price_cents" do
      item = create(:quotation_item, agency: agency, quotation_day: day,
                    quantity: 70, unit_cost_cents: 45_000, unit_price_cents: 51_750)
      expect(item.total_price_cents).to eq(70 * 51_750)
    end

    it "recomputes totals when quantity changes" do
      item = create(:quotation_item, agency: agency, quotation_day: day,
                    quantity: 10, unit_cost_cents: 40_000, unit_price_cents: 46_000)
      item.update!(quantity: 12)
      expect(item.total_cost_cents).to eq(12 * 40_000)
    end
  end

  describe "money fields" do
    it "exposes unit_cost as Money object" do
      item = create(:quotation_item, agency: agency, quotation_day: day, unit_cost_cents: 45_000)
      expect(item.unit_cost).to be_a(Money)
      expect(item.unit_cost.cents).to eq(45_000)
    end
  end
end
