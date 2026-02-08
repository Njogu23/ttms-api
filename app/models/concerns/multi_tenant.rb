module MultiTenant
  extend ActiveSupport::Concern

  included do
    belongs_to :agency

    default_scope { where(agency_id: Current.agency&.id) if Current.agency }

    before_validation :set_agency_id, on: :create

    validates :agency_id, presence: true
  end

  private

  def set_agency_id
    self.agency_id ||= Current.agency&.id
  end

  class_methods do
    def unscopped_by_tenant
      unscopped
    end

    def with_agency(agency)
      previous_agency = Current.agency
      Current.agency = agency
      yield
    ensure
      Current.agency = previous_agency
    end
  end
end
