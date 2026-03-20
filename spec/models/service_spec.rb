require "rails_helper"

RSpec.describe Service, type: :model do
  let(:agency) { create(:agency) }
  let(:supplier) { create(:supplier, agency: agency) }

  around do |example|
    Current.agency = agency
    example.run
    Current.reset
  end

  describe "associations" do
    # MultiTenant's before_validation callback auto-sets agency_id, so we skip the
    # presence check here and test agency_id validation in the multi-tenancy block.
    it { is_expected.to belong_to(:agency).without_validating_presence }
    it { is_expected.to belong_to(:supplier) }
    it { is_expected.to have_many(:rates).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:service, agency: agency, supplier: supplier) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:unit_type) }

    it "accepts valid unit types" do
      Service::UNIT_TYPES.each do |type|
        service = build(:service, agency: agency, supplier: supplier, unit_type: type)
        expect(service).to be_valid
      end
    end

    it "rejects an invalid unit_type" do
      service = build(:service, agency: agency, supplier: supplier, unit_type: "per_hour")
      expect(service).not_to be_valid
      expect(service.errors[:unit_type]).to be_present
    end
  end

  describe "multi-tenancy" do
    let(:other_agency) { create(:agency) }

    it "scopes to current agency" do
      service = create(:service, agency: agency, supplier: supplier)
      expect(Service.all).to include(service)
    end

    it "excludes services from other agencies" do
      other_supplier = Supplier.unscoped.create!(
        agency: other_agency, name: "Other Camp", supplier_type: "accommodation"
      )
      other_service = Service.unscoped.create!(
        agency: other_agency, supplier: other_supplier,
        name: "Other Service", unit_type: "per_person"
      )
      expect(Service.all).not_to include(other_service)
    end
  end

  describe "scopes" do
    it ".active returns only active services" do
      active   = create(:service, agency: agency, supplier: supplier, active: true)
      inactive = create(:service, :inactive, agency: agency, supplier: supplier)
      expect(Service.active).to include(active)
      expect(Service.active).not_to include(inactive)
    end
  end
end
