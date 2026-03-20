FactoryBot.define do
  factory :rate do
    association :service
    association :agency

    amount_cents { 45_000 }  # USD 450.00 per person
    currency { "USD" }
    season_name { "peak" }
    valid_from { Date.new(2025, 7, 1) }
    valid_to { Date.new(2025, 10, 31) }
    pax_tier_min { 1 }
    pax_tier_max { 2 }
    resident { false }

    trait :shoulder do
      amount_cents { 32_000 }  # USD 320.00
      season_name { "shoulder" }
      valid_from { Date.new(2025, 4, 1) }
      valid_to { Date.new(2025, 6, 30) }
    end

    trait :low do
      amount_cents { 22_000 }  # USD 220.00
      season_name { "low" }
      valid_from { Date.new(2025, 11, 1) }
      valid_to { Date.new(2026, 3, 31) }
    end

    trait :resident do
      amount_cents { 18_000 }  # KES-equivalent discounted rate
      currency { "KES" }
      resident { true }
    end

    trait :group do
      amount_cents { 38_000 }  # Group rate (3–6 pax)
      pax_tier_min { 3 }
      pax_tier_max { 6 }
    end

    trait :park_fee do
      amount_cents { 8_000 }   # USD 80.00 KWS non-resident adult
      season_name { nil }
      valid_from { Date.new(2025, 1, 1) }
      valid_to { Date.new(2025, 12, 31) }
      pax_tier_min { nil }
      pax_tier_max { nil }
    end

    trait :vehicle_rate do
      amount_cents { 40_000 }  # USD 400.00 per vehicle/day
      season_name { "peak" }
      pax_tier_min { nil }
      pax_tier_max { nil }
    end

    trait :kes do
      currency { "KES" }
      amount_cents { 5_500_00 } # KES 5,500.00 stored in cents
      resident { true }
    end
  end
end
