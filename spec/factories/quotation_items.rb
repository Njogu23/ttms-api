FactoryBot.define do
  factory :quotation_item do
    association :quotation_day
    association :agency
    name { "Sarova Mara Game Camp — Standard Tent Full Board" }
    description { "En-suite tented accommodation with all meals included" }
    unit_type { "per_person" }
    quantity { 70 }
    unit_cost_cents { 45_000 }   # USD 450.00 per person (cost from supplier)
    unit_price_cents { 51_750 }  # USD 517.50 per person (15% markup)
    notes { "Peak season Jul-Oct rate. Non-resident." }
    position { 1 }

    trait :accommodation do
      name { "Sarova Mara Game Camp — Standard Tent Full Board" }
      unit_type { "per_person" }
      quantity { 70 }
      unit_cost_cents { 45_000 }
      unit_price_cents { 51_750 }
    end

    trait :game_drive do
      name { "Full-Day Game Drive — 4x4 Land Cruiser" }
      description { "Private pop-up roof 4x4, up to 7 pax per vehicle" }
      unit_type { "per_vehicle" }
      quantity { 10 }              # 10 vehicles for 70 pax
      unit_cost_cents { 40_000 }   # USD 400.00 per vehicle
      unit_price_cents { 46_000 }  # USD 460.00 per vehicle (15% markup)
    end

    trait :park_fee do
      name { "Masai Mara Non-Resident Adult Entry" }
      description { "KWS daily park entry fee per adult" }
      unit_type { "per_person" }
      quantity { 70 }
      unit_cost_cents { 8_000 }    # USD 80.00 per person
      unit_price_cents { 9_200 }   # USD 92.00 per person (15% markup)
    end

    trait :balloon do
      name { "Hot Air Balloon Safari with Bush Breakfast" }
      description { "One-hour dawn balloon flight with champagne bush breakfast" }
      unit_type { "per_person" }
      quantity { 70 }
      unit_cost_cents { 55_000 }   # USD 550.00 per person
      unit_price_cents { 63_250 }  # USD 632.50 per person (15% markup)
    end

    trait :flat_fee do
      name { "MICE Welcome Dinner — Exclusive Bush Setup" }
      description { "Private welcome dinner for the full group" }
      unit_type { "flat_fee" }
      quantity { 1 }
      unit_cost_cents { 500_000 }  # USD 5,000.00 flat
      unit_price_cents { 575_000 } # USD 5,750.00 (15% markup)
    end
  end
end
