class Rate < ApplicationRecord
  include MultiTenant

  SEASON_NAMES = %w[peak shoulder low].freeze

  belongs_to :service

  validates :amount_cents, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :currency, presence: true
  validates :season_name, inclusion: { in: SEASON_NAMES }, allow_blank: true
end
