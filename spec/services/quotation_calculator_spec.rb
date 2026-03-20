require "rails_helper"

RSpec.describe QuotationCalculator do
  let(:agency)    { create(:agency) }
  let(:quotation) { create(:quotation, agency: agency) }

  around do |example|
    Current.agency = agency
    example.run
    Current.reset
  end

  def create_day(day_number)
    create(:quotation_day, agency: agency, quotation: quotation, day_number: day_number)
  end

  def create_item(day, cost:, price:, qty: 1)
    # Bypass item callbacks to set raw values; calculator should still aggregate correctly
    create(:quotation_item, agency: agency, quotation_day: day,
           unit_cost_cents: cost, unit_price_cents: price, quantity: qty,
           total_cost_cents: qty * cost, total_price_cents: qty * price)
  end

  describe "#recalculate!" do
    it "sums total_cost_cents across all items" do
      day1 = create_day(1)
      day2 = create_day(2)
      create_item(day1, cost: 45_000, price: 51_750, qty: 70)
      create_item(day2, cost: 40_000, price: 46_000, qty: 10)

      described_class.new(quotation).recalculate!

      quotation.reload
      expected_cost = (70 * 45_000) + (10 * 40_000)
      expect(quotation.total_cost_cents).to eq(expected_cost)
    end

    it "sums total_price_cents across all items" do
      day1 = create_day(1)
      create_item(day1, cost: 45_000, price: 51_750, qty: 70)

      described_class.new(quotation).recalculate!

      quotation.reload
      expect(quotation.total_price_cents).to eq(70 * 51_750)
    end

    it "calculates profit as price - cost" do
      day1 = create_day(1)
      create_item(day1, cost: 45_000, price: 51_750, qty: 70)

      described_class.new(quotation).recalculate!

      quotation.reload
      expected_cost  = 70 * 45_000
      expected_price = 70 * 51_750
      expect(quotation.profit_cents).to eq(expected_price - expected_cost)
    end

    it "sets totals to 0 when quotation has no items" do
      quotation.update_columns(total_cost_cents: 999, total_price_cents: 999, profit_cents: 999)
      described_class.new(quotation).recalculate!

      quotation.reload
      expect(quotation.total_cost_cents).to eq(0)
      expect(quotation.total_price_cents).to eq(0)
      expect(quotation.profit_cents).to eq(0)
    end

    it "aggregates items across multiple days correctly" do
      days = (1..5).map { |n| create_day(n) }
      days.each { |d| create_item(d, cost: 10_000, price: 12_000, qty: 2) }

      described_class.new(quotation).recalculate!

      quotation.reload
      expect(quotation.total_cost_cents).to eq(5 * 2 * 10_000)
      expect(quotation.total_price_cents).to eq(5 * 2 * 12_000)
      expect(quotation.profit_cents).to eq(5 * 2 * 2_000)
    end
  end
end
