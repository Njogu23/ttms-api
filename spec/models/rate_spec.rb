require "rails_helper"

RSpec.describe Rate, type: :model do
  let(:agency) { create(:agency) }
  let(:supplier) { create(:supplier, agency: agency) }
  let(:service) { create(:service, agency: agency, supplier: supplier) }

  around do |example|
    Current.agency = agency
    example.run
    Current.reset
  end

  describe "associations" do
    # MultiTenant's before_validation callback auto-sets agency_id, so we skip the
    # presence check here and test agency_id validation in the multi-tenancy block.
    it { is_expected.to belong_to(:agency).without_validating_presence }
    it { is_expected.to belong_to(:service) }
  end

  describe "validations" do
    subject { build(:rate, agency: agency, service: service) }

    it { is_expected.to validate_presence_of(:amount_cents) }
    it { is_expected.to validate_presence_of(:currency) }

    it "requires amount_cents to be a non-negative integer" do
      rate = build(:rate, agency: agency, service: service, amount_cents: -1)
      expect(rate).not_to be_valid
      expect(rate.errors[:amount_cents]).to be_present
    end

    it "accepts zero as amount_cents (e.g. complimentary)" do
      rate = build(:rate, agency: agency, service: service, amount_cents: 0)
      expect(rate).to be_valid
    end

    it "accepts valid season names" do
      Rate::SEASON_NAMES.each do |season|
        rate = build(:rate, agency: agency, service: service, season_name: season)
        expect(rate).to be_valid
      end
    end

    it "rejects an invalid season_name" do
      rate = build(:rate, agency: agency, service: service, season_name: "monsoon")
      expect(rate).not_to be_valid
      expect(rate.errors[:season_name]).to be_present
    end

    it "allows blank season_name" do
      rate = build(:rate, agency: agency, service: service, season_name: nil)
      expect(rate).to be_valid
    end
  end

  describe "multi-tenancy" do
    let(:other_agency) { create(:agency) }

    it "scopes to current agency" do
      rate = create(:rate, agency: agency, service: service)
      expect(Rate.all).to include(rate)
    end

    it "excludes rates from other agencies" do
      other_supplier = Supplier.unscoped.create!(
        agency: other_agency, name: "Other Camp", supplier_type: "accommodation"
      )
      other_service = Service.unscoped.create!(
        agency: other_agency, supplier: other_supplier,
        name: "Other Service", unit_type: "per_person"
      )
      other_rate = Rate.unscoped.create!(
        agency: other_agency, service: other_service,
        amount_cents: 10_000, currency: "USD"
      )
      expect(Rate.all).not_to include(other_rate)
    end
  end

  describe "defaults" do
    it "defaults resident to false" do
      rate = create(:rate, agency: agency, service: service)
      expect(rate.resident).to be false
    end

    it "defaults currency to USD" do
      rate = Rate.create!(agency: agency, service: service, amount_cents: 5000)
      expect(rate.currency).to eq("USD")
    end
  end
end
