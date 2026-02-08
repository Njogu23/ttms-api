class Current < ActiveSupport::CurrentAttributes
  attribute :user, :Agency

  def user_id
    user&.id
  end

  def agency_id
    agency&.id
  end
end
