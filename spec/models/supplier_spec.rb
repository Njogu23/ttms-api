require "rails_helper"

RSpec.describe Supplier, type: :model do
  let(:agency) { create(:agency) }

  around do |example|
    Current.agency = agency
    example.run
    Current.reset
  end

  describe "associations" do
    # MultiTenant's before_validation callback auto-sets agency_id, so we skip the
    # presence check here and test agency_id validation in the multi-tenancy block.
    it { is_expected.to belong_to(:agency).without_validating_presence }
    it { is_expected.to have_many(:services).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:supplier, agency: agency) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:supplier_type) }

    it "accepts valid supplier types" do
      Supplier::SUPPLIER_TYPES.each do |type|
        supplier = build(:supplier, agency: agency, supplier_type: type)
        expect(supplier).to be_valid
      end
    end

    it "rejects an invalid supplier_type" do
      supplier = build(:supplier, agency: agency, supplier_type: "unknown")
      expect(supplier).not_to be_valid
      expect(supplier.errors[:supplier_type]).to be_present
    end
  end

  describe "multi-tenancy" do
    let(:other_agency) { create(:agency) }

    it "scopes to current agency" do
      supplier = create(:supplier, agency: agency)
      expect(Supplier.all).to include(supplier)
    end

    it "excludes suppliers from other agencies" do
      other_supplier = Supplier.unscoped.create!(
        agency: other_agency,
        name: "Other Camp",
        supplier_type: "accommodation"
      )
      expect(Supplier.all).not_to include(other_supplier)
    end

    it "auto-assigns agency_id on create" do
      supplier = Supplier.create!(name: "Keekorok Lodge", supplier_type: "accommodation")
      expect(supplier.agency_id).to eq(agency.id)
    end
  end

  describe "scopes" do
    it ".active returns only active suppliers" do
      active   = create(:supplier, agency: agency, active: true)
      inactive = create(:supplier, :inactive, agency: agency)
      expect(Supplier.active).to include(active)
      expect(Supplier.active).not_to include(inactive)
    end
  end
end
