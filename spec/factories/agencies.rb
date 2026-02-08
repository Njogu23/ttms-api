FactoryBot.define do
  factory :agency do
    name { Faker::Company.name }
    sequence(:subdomain) { |n| "agency-#{n}" }
    status { 'trial' }
    settings { {} }
    branding { {} }

    trait :active do
      status { 'active' }
    end

    trait :expired_trial do
      status { 'trial' }
      trial_ends_at { 5.days.ago }
    end
  end
end
