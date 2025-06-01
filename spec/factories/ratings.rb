FactoryBot.define do
  factory :rating do
    user { nil }
    beer { nil }
    rating { 1 }
    notes { "MyText" }
    created_at { "2025-06-01 14:06:05" }
  end
end
