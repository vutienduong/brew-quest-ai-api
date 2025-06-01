FactoryBot.define do
  factory :beer do
    name { "MyString" }
    brewery { "MyString" }
    style { "MyString" }
    abv { "9.99" }
    description { "MyText" }
    flavor_notes { "" }
    image_url { "MyString" }
    country { "MyString" }
  end
end
