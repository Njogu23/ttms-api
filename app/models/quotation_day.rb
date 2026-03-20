class QuotationDay < ApplicationRecord
  include MultiTenant

  belongs_to :quotation
  has_many :quotation_items, dependent: :destroy

  validates :day_number, presence: true,
                         numericality: { only_integer: true, greater_than: 0 },
                         uniqueness: { scope: :quotation_id }
  validates :title, presence: true

  before_save :compute_date

  def computed_date
    return nil unless quotation&.travel_start_date && day_number
    quotation.travel_start_date + (day_number - 1).days
  end

  private

  def compute_date
    self.date = computed_date
  end
end
