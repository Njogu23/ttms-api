require "rails_helper"

RSpec.describe QuotationDay, type: :model do
  let(:agency)    { create(:agency) }
  let(:quotation) { create(:quotation, agency: agency, travel_start_date: Date.new(2025, 8, 1)) }

  around do |example|
    Current.agency = agency
    example.run
    Current.reset
  end

  describe "associations" do
    it { is_expected.to belong_to(:agency).without_validating_presence }
    it { is_expected.to belong_to(:quotation) }
    it { is_expected.to have_many(:quotation_items).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:quotation_day, agency: agency, quotation: quotation, day_number: 1) }

    it { is_expected.to validate_presence_of(:day_number) }
    it { is_expected.to validate_presence_of(:title) }

    it "enforces unique day_number within a quotation" do
      create(:quotation_day, agency: agency, quotation: quotation, day_number: 1)
      dup = build(:quotation_day, agency: agency, quotation: quotation, day_number: 1)
      expect(dup).not_to be_valid
      expect(dup.errors[:day_number]).to be_present
    end

    it "allows same day_number across different quotations" do
      other_q = create(:quotation, agency: agency)
      create(:quotation_day, agency: agency, quotation: quotation, day_number: 1)
      day = build(:quotation_day, agency: agency, quotation: other_q, day_number: 1)
      expect(day).to be_valid
    end
  end

  describe "date calculation" do
    it "computes date from quotation start + day_number - 1" do
      day = create(:quotation_day, agency: agency, quotation: quotation, day_number: 3)
      expect(day.date).to eq(Date.new(2025, 8, 3))
    end

    it "sets date nil when quotation has no travel_start_date" do
      q = create(:quotation, agency: agency, travel_start_date: nil)
      day = create(:quotation_day, agency: agency, quotation: q, day_number: 1)
      expect(day.date).to be_nil
    end

    it "computes day 1 as travel_start_date itself" do
      day = create(:quotation_day, agency: agency, quotation: quotation, day_number: 1)
      expect(day.date).to eq(Date.new(2025, 8, 1))
    end
  end
end
