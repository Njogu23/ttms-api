FactoryBot.define do
  factory :quotation do
    association :agency
    title { "5-Day Masai Mara Safari — Bush & Beyond" }
    client_name { "Horizon Events Ltd" }
    client_email { "bookings@horizonevents.co.ke" }
    client_phone { "+254 722 100 200" }
    group_size { 70 }
    number_of_rooms { 35 }
    travel_start_date { Date.new(2025, 8, 1) }
    travel_end_date { Date.new(2025, 8, 5) }
    status { "draft" }
    currency { "USD" }
    markup_type { "percentage" }
    default_markup_percentage { 15.0 }
    valid_until { Date.new(2025, 6, 30) }
    notes { "MICE group — 70 delegates from corporate retreat. Require private vehicles and full board." }
    total_cost_cents { 0 }
    total_price_cents { 0 }
    profit_cents { 0 }

    trait :sent do
      status { "sent" }
    end

    trait :accepted do
      status { "accepted" }
    end

    trait :with_days do
      after(:create) do |quotation|
        create(:quotation_day, :day1_arrival,    quotation: quotation, agency: quotation.agency, day_number: 1, position: 1)
        create(:quotation_day, :day2_mara_drive, quotation: quotation, agency: quotation.agency, day_number: 2, position: 2)
        create(:quotation_day, :day3_balloon,    quotation: quotation, agency: quotation.agency, day_number: 3, position: 3)
        create(:quotation_day, :day4_game_drive, quotation: quotation, agency: quotation.agency, day_number: 4, position: 4)
        create(:quotation_day, :day5_departure,  quotation: quotation, agency: quotation.agency, day_number: 5, position: 5)
      end
    end

    trait :fixed_markup do
      markup_type { "fixed" }
      default_markup_percentage { 0 }
    end
  end
end
