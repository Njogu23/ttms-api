class ServiceBlueprint < BaseBlueprint
  fields :id, :name, :description, :service_type, :unit_type, :active, :supplier_id

  field :created_at do |service|
    service.created_at.strftime("%Y-%m-%d")
  end

  view :with_rates do
    include_view :default

    association :rates, blueprint: RateBlueprint
  end
end
