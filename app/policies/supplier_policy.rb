class SupplierPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    same_agency?
  end

  def create?
    admin?
  end

  def update?
    admin? && same_agency?
  end

  def destroy?
    admin? && same_agency?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(agency_id: user.agency_id)
    end
  end
end
