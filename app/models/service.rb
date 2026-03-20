class Service < ApplicationRecord
  include MultiTenant

  UNIT_TYPES = %w[per_person per_room per_vehicle per_group flat_fee].freeze

  belongs_to :supplier
  has_many :rates, dependent: :destroy

  validates :name, presence: true
  validates :unit_type, presence: true, inclusion: { in: UNIT_TYPES }

  scope :active, -> { where(active: true) }
end
