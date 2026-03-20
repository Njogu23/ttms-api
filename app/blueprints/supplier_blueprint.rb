class SupplierBlueprint < BaseBlueprint
  fields :id, :name, :supplier_type, :contact_email, :contact_phone, :location, :notes, :active

  field :created_at do |supplier|
    supplier.created_at.strftime("%Y-%m-%d")
  end

  view :with_services do
    include_view :default

    association :services, blueprint: ServiceBlueprint, view: :with_rates
  end
end
