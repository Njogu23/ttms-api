class QuotationItemBlueprint < BaseBlueprint
  fields :id, :name, :description, :unit_type, :quantity,
         :unit_cost_cents, :unit_price_cents,
         :total_cost_cents, :total_price_cents,
         :notes, :position, :service_id, :rate_id

  field :unit_cost do |item|
    item.unit_cost_cents / 100.0
  end

  field :unit_price do |item|
    item.unit_price_cents / 100.0
  end

  field :total_cost do |item|
    item.total_cost_cents / 100.0
  end

  field :total_price do |item|
    item.total_price_cents / 100.0
  end
end
