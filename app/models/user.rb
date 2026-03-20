class User < ApplicationRecord
  include MultiTenant
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist


  validates :first_name, :last_name, presence: true
  validates :role, presence: true, inclusion: { in: %w[admin agent operations finance] }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP },
                    uniqueness: { scope: :agency_id, case_sensitive: false }
  validates :password, presence: true, length: { minimum: 8 }, if: :password_required?
  validates :password_confirmation, presence: true, if: :password_required?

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

  def jwt_payload
    {
      "agency_id" => agency_id,
      "role" => role,
      "name" => full_name
    }
  end

  def self.find_for_database_authentication(warden_conditions)
    unscoped.find_by(email: warden_conditions[:email])
  end

  def self.find_for_jwt_authentication(sub)
    unscoped.find(sub)
  end

  protected

  def password_required?
    !persisted? || !password.nil? || !password_confirmation.nil?
  end
end
