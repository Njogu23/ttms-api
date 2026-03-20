require "rails_helper"

RSpec.describe Quotation, type: :model do
  let(:agency) { create(:agency) }

  around do |example|
    Current.agency = agency
    example.run
    Current.reset
  end

  describe "associations" do
    it { is_expected.to belong_to(:agency).without_validating_presence }
    it { is_expected.to have_many(:quotation_days).dependent(:destroy) }
    it { is_expected.to have_many(:quotation_items).through(:quotation_days) }
  end

  describe "validations" do
    subject { build(:quotation, agency: agency) }

    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:client_name) }
    it { is_expected.to validate_presence_of(:currency) }

    it "accepts valid statuses" do
      Quotation::STATUS_TYPES.each do |status|
        expect(build(:quotation, agency: agency, status: status)).to be_valid
      end
    end

    it "rejects invalid status" do
      q = build(:quotation, agency: agency, status: "pending")
      expect(q).not_to be_valid
    end

    it "accepts valid markup types" do
      Quotation::MARKUP_TYPES.each do |type|
        expect(build(:quotation, agency: agency, markup_type: type)).to be_valid
      end
    end

    it "rejects invalid markup_type" do
      expect(build(:quotation, agency: agency, markup_type: "flat")).not_to be_valid
    end

    it "rejects non-positive group_size" do
      expect(build(:quotation, agency: agency, group_size: 0)).not_to be_valid
    end

    it "allows nil group_size" do
      expect(build(:quotation, agency: agency, group_size: nil)).to be_valid
    end
  end

  describe "quotation number" do
    it "auto-generates a quotation number on create" do
      q = create(:quotation, agency: agency)
      expect(q.quotation_number).to match(/\AQUO-\d{6}-\d{3}\z/)
    end

    it "generates sequential numbers for the same agency and month" do
      q1 = create(:quotation, agency: agency)
      q2 = create(:quotation, agency: agency)
      seq1 = q1.quotation_number.split("-").last.to_i
      seq2 = q2.quotation_number.split("-").last.to_i
      expect(seq2).to eq(seq1 + 1)
    end

    it "scopes numbering per agency" do
      other = create(:agency)
      Quotation.with_agency(other) { create(:quotation, agency: other) }
      q = create(:quotation, agency: agency)
      expect(q.quotation_number).to end_with("-001")
    end
  end

  describe "money fields" do
    it "exposes money objects via monetize" do
      q = create(:quotation, agency: agency, total_cost_cents: 100_000)
      expect(q.total_cost).to be_a(Money)
      expect(q.total_cost.cents).to eq(100_000)
    end
  end

  describe "multi-tenancy" do
    let(:other_agency) { create(:agency) }

    it "scopes to current agency" do
      q = create(:quotation, agency: agency)
      expect(Quotation.all).to include(q)
    end

    it "excludes quotations from other agencies" do
      other_q = Quotation.with_agency(other_agency) { create(:quotation, agency: other_agency) }
      expect(Quotation.all).not_to include(other_q)
    end
  end
end
