class Current < ActiveSupport::CurrentAttributes
  attribute :user
  attribute :agency

  def user_id
    user&.id
  end

  def agency_id
    agency&.id
  end
end
