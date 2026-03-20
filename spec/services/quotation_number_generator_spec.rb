require "rails_helper"

RSpec.describe QuotationNumberGenerator do
  let(:agency) { create(:agency) }

  around do |example|
    Current.agency = agency
    example.run
    Current.reset
  end

  describe "#generate" do
    it "returns a formatted quotation number" do
      number = described_class.new(agency).generate
      expect(number).to match(/\AQUO-\d{6}-\d{3}\z/)
    end

    it "starts at 001 for the first quotation of the month" do
      number = described_class.new(agency).generate
      expect(number).to end_with("-001")
    end

    it "uses the current year and month in the number" do
      month_code = Date.current.strftime("%Y%m")
      number = described_class.new(agency).generate
      expect(number).to include(month_code)
    end

    it "increments sequentially" do
      create(:quotation, agency: agency)  # QUO-YYYYMM-001
      number = described_class.new(agency).generate
      expect(number).to end_with("-002")
    end

    it "sequences are scoped per agency" do
      other_agency = create(:agency)
      Quotation.with_agency(other_agency) { create(:quotation, agency: other_agency) }
      number = described_class.new(agency).generate
      expect(number).to end_with("-001")
    end

    it "continues sequence when existing quotations are present" do
      create(:quotation, agency: agency)
      create(:quotation, agency: agency)
      number = described_class.new(agency).generate
      expect(number).to end_with("-003")
    end
  end
end
