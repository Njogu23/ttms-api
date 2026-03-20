class QuotationPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    same_agency?
  end

  def create?
    user.role.in?(%w[admin agent]) && same_agency?
  end

  def update?
    user.role.in?(%w[admin agent]) && same_agency?
  end

  def destroy?
    user.role.in?(%w[admin agent]) && same_agency?
  end

  def recalculate?
    user.role.in?(%w[admin agent]) && same_agency?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(agency_id: user.agency_id)
    end
  end
end
