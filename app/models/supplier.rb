class Supplier < ApplicationRecord
  include MultiTenant

  SUPPLIER_TYPES = %w[accommodation transport activity meal park_fee].freeze

  has_many :services, dependent: :destroy

  validates :name, presence: true
  validates :supplier_type, presence: true, inclusion: { in: SUPPLIER_TYPES }

  scope :active, -> { where(active: true) }
end
