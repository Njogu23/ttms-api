# app/controllers/concerns/tenant_scoped.rb
module TenantScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_current_tenant
    before_action :verify_tenant_access
  end

  private

  def set_current_tenant
    if current_user
      Current.user = current_user
      Current.agency = current_user.agency
    end
  end

  def verify_tenant_access
    unless Current.agency
      render json: {
        error: "Agency not found. Please check your subdomain."
      }, status: :not_found
    end
  end

  def current_agency
    Current.agency
  end
end
