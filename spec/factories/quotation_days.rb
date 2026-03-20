FactoryBot.define do
  factory :quotation_day do
    association :quotation
    association :agency
    day_number { 1 }
    title { "Day 1 — Arrival" }
    description { "Arrive at JKIA, transfer to Nairobi hotel." }
    position { 1 }

    trait :day1_arrival do
      day_number { 1 }
      title { "Day 1 — Arrival & Nairobi City Tour" }
      description { "Arrive at Jomo Kenyatta International Airport. MICE welcome briefing, transfer to hotel, Nairobi city tour." }
      position { 1 }
    end

    trait :day2_mara_drive do
      day_number { 2 }
      title { "Day 2 — Nairobi to Masai Mara (Flight)" }
      description { "Morning charter flight from Wilson Airport to Keekorok airstrip. Afternoon game drive." }
      position { 2 }
    end

    trait :day3_balloon do
      day_number { 3 }
      title { "Day 3 — Hot Air Balloon Safari" }
      description { "Pre-dawn wake-up, hot air balloon flight over the Mara, champagne bush breakfast, afternoon leisure." }
      position { 3 }
    end

    trait :day4_game_drive do
      day_number { 4 }
      title { "Day 4 — Full-Day Game Drive" }
      description { "Full day in the Masai Mara conservancy. Packed lunch in the bush, sundowners at sunset." }
      position { 4 }
    end

    trait :day5_departure do
      day_number { 5 }
      title { "Day 5 — Departure" }
      description { "Morning nature walk, transfer to airstrip, charter flight back to Nairobi, depart." }
      position { 5 }
    end
  end
end
