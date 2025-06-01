FactoryBot.define do
  factory :forum_post do
    user { nil }
    title { "MyString" }
    content { "MyText" }
    category { "MyString" }
  end
end
