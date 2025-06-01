FactoryBot.define do
  factory :chat_message do
    user { nil }
    content { "MyText" }
    ai_response { "MyText" }
    timestamp { "2025-06-01 14:06:27" }
  end
end
