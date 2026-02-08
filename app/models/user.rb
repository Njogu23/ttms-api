class User < ApplicationRecord
  include MultiTenant
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :trackable


  validates :first_name, :last_name, presence: true
  validates :role, presence: true, inclusion: { in: %w[admin agent operations finance] }
  validates :email, uniqueness: { scope: :agency_id, case_sensitive: false }

  scope :active, -> { where(active: true) }
  scope :admins, -> { where(role: "admin") }
  scope :agents, -> { where(role: "agent") }

  def full_name
    "#{first_name} #{last_name}"
  end

  def admin?
    role == "admin"
  end

  def can_manage_users?
    admin?
  end

  def update_last_active!
    update_column(:last_active_at, Time.current)
  end
end
