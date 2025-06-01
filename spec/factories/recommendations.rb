FactoryBot.define do
  factory :recommendation do
    user { nil }
    beer { nil }
    ai_score { "9.99" }
    reason { "MyText" }
    generated_at { "2025-06-01 14:06:21" }
  end
end
