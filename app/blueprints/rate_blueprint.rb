class RateBlueprint < BaseBlueprint
  fields :id, :amount_cents, :currency, :season_name, :valid_from, :valid_to,
         :pax_tier_min, :pax_tier_max, :resident, :service_id

  field :amount do |rate|
    rate.amount_cents / 100.0
  end

  field :valid_from do |rate|
    rate.valid_from&.strftime("%Y-%m-%d")
  end

  field :valid_to do |rate|
    rate.valid_to&.strftime("%Y-%m-%d")
  end
end
