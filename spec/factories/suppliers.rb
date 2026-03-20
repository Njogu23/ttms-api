FactoryBot.define do
  factory :supplier do
    association :agency
    name { "Sarova Mara Game Camp" }
    supplier_type { "accommodation" }
    contact_email { "reservations@sarovamara.com" }
    contact_phone { "+254 20 271 6000" }
    location { "Maasai Mara, Kenya" }
    notes { "Premier luxury tented camp on the Mara River" }
    active { true }

    trait :transport do
      name { "Cheetah Safaris Ltd" }
      supplier_type { "transport" }
      contact_email { "ops@cheetahsafaris.co.ke" }
      contact_phone { "+254 722 345 678" }
      location { "Nairobi, Kenya" }
      notes { "4x4 safari vehicles and airport transfers across Kenya" }
    end

    trait :activity do
      name { "Balloon Safaris Kenya" }
      supplier_type { "activity" }
      contact_email { "bookings@balloonsafaris.co.ke" }
      contact_phone { "+254 733 456 789" }
      location { "Maasai Mara, Kenya" }
      notes { "Dawn hot air balloon flights over the Mara ecosystem" }
    end

    trait :meal do
      name { "Bush Meals Africa" }
      supplier_type { "meal" }
      contact_email { "catering@bushmeals.co.ke" }
      contact_phone { "+254 711 567 890" }
      location { "Amboseli, Kenya" }
      notes { "Bush breakfasts, sundowners, and full-board catering" }
    end

    trait :park_fee do
      name { "Kenya Wildlife Service" }
      supplier_type { "park_fee" }
      contact_email { "fees@kws.go.ke" }
      contact_phone { "+254 20 600 0800" }
      location { "Nairobi, Kenya" }
      notes { "Official KWS park entry and conservancy fees" }
    end

    trait :inactive do
      active { false }
    end
  end
end
