class Quotation < ApplicationRecord
  include MultiTenant

  STATUS_TYPES = %w[draft sent accepted rejected expired].freeze
  MARKUP_TYPES = %w[percentage fixed].freeze

  monetize :total_cost_cents, allow_nil: false, disable_validation: true
  monetize :total_price_cents, allow_nil: false, disable_validation: true
  monetize :profit_cents, allow_nil: false, disable_validation: true

  has_many :quotation_days, dependent: :destroy
  has_many :quotation_items, through: :quotation_days

  validates :title, presence: true
  validates :client_name, presence: true
  validates :status, inclusion: { in: STATUS_TYPES }
  validates :markup_type, inclusion: { in: MARKUP_TYPES }
  validates :currency, presence: true
  validates :group_size, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :number_of_rooms, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :quotation_number, uniqueness: { scope: :agency_id }, allow_nil: true

  before_create :assign_quotation_number

  scope :draft,    -> { where(status: "draft") }
  scope :sent,     -> { where(status: "sent") }
  scope :accepted, -> { where(status: "accepted") }

  private

  def assign_quotation_number
    self.quotation_number ||= QuotationNumberGenerator.new(agency).generate
  end
end
