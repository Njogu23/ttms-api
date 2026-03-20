class Agency < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :suppliers, dependent: :destroy
  has_many :services, dependent: :destroy
  has_many :rates, dependent: :destroy
  has_many :quotations, dependent: :destroy
  has_many :quotation_days, dependent: :destroy
  has_many :quotation_items, dependent: :destroy

  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :subdomain, presence: true, uniqueness: { case_sensitive: false },
                        format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/,
                                  message: "only lowercase letters, numbers, and hyphens allowed" },
                        length: { minimum: 3, maximum: 63 }
  validates :status, presence: true, inclusion: { in: %w[trial active past_due cancelled] }

  before_validation :normalize_subdomain
  after_create :set_trial_period

  scope :active, -> { where(status: [ "trial", "active" ]) }
  scope :trial, -> { where(status: "trial") }
  scope :subscribed, -> { where(status: "active") }

  def active?
    [ "trial", "active" ].include?(status)
  end

  def trial?
    status == "trial"
  end

  def trial_expired?
    trial? && trial_ends_at && trial_ends_at < Date.current
  end

  def days_remaining_in_trial
    return unless trial? && trial_ends_at
    (trial_ends_at - Date.current).to_i
  end

  private

  # Make subdomain lowercase and remove spaces, etc.
  def normalize_subdomain
    self.subdomain = subdomain.to_s.strip.downcase.gsub(/\s+/, "-")
  end

  # Set trial end date for 30 days
  def set_trial_period
    update_column(:trial_ends_at, 30.days.from_now.to_date) if trial_ends_at.nil?
  end
end
