class QuotationItem < ApplicationRecord
  include MultiTenant

  monetize :unit_cost_cents, allow_nil: false, disable_validation: true
  monetize :unit_price_cents, allow_nil: false, disable_validation: true
  monetize :total_cost_cents, allow_nil: false, disable_validation: true
  monetize :total_price_cents, allow_nil: false, disable_validation: true

  belongs_to :quotation_day
  belongs_to :service, optional: true
  belongs_to :rate, optional: true

  validates :name, presence: true
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_type, inclusion: { in: Service::UNIT_TYPES }, allow_blank: true

  before_save :compute_totals
  after_save :recalculate_quotation
  after_destroy :recalculate_quotation

  private

  def compute_totals
    self.total_cost_cents  = quantity.to_i * unit_cost_cents.to_i
    self.total_price_cents = quantity.to_i * unit_price_cents.to_i
  end

  def recalculate_quotation
    QuotationCalculator.new(quotation_day.quotation).recalculate!
  end
end
