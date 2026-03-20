FactoryBot.define do
  factory :service do
    association :supplier
    association :agency

    name { "Standard Tent — Full Board" }
    description { "En-suite tented accommodation with full board meals included" }
    service_type { "accommodation" }
    unit_type { "per_person" }
    active { true }

    trait :per_room do
      name { "Luxury Suite — Bed & Breakfast" }
      description { "Luxury suite with private veranda and breakfast included" }
      unit_type { "per_room" }
    end

    trait :per_vehicle do
      name { "Full-Day Game Drive — 4x4 Land Cruiser" }
      description { "Private game drive in a pop-up roof 4x4, up to 7 pax" }
      service_type { "transport" }
      unit_type { "per_vehicle" }
    end

    trait :park_entry do
      name { "Maasai Mara Non-Resident Adult Entry" }
      description { "Daily park entry fee for non-resident adults" }
      service_type { "park_fee" }
      unit_type { "per_person" }
    end

    trait :vehicle_entry do
      name { "Vehicle Entry Fee — Maasai Mara" }
      description { "Daily vehicle entry fee (vehicles up to 3.5 tonnes)" }
      service_type { "park_fee" }
      unit_type { "per_vehicle" }
    end

    trait :balloon do
      name { "Hot Air Balloon Safari with Bush Breakfast" }
      description { "One-hour dawn balloon flight with champagne bush breakfast" }
      service_type { "activity" }
      unit_type { "per_person" }
    end

    trait :flat_fee do
      name { "Bush Wedding Package" }
      description { "Full-day exclusive bush wedding setup including decor and catering" }
      service_type { "activity" }
      unit_type { "flat_fee" }
    end

    trait :inactive do
      active { false }
    end
  end
end
