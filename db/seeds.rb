# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create sample beers - Vietnamese and International
vietnamese_beers = [
  {
    name: "Jasmine IPA",
    brewery: "Pasteur Street Brewing",
    style: "IPA",
    abv: 6.2,
    description: "A unique Vietnamese IPA brewed with jasmine flowers, offering floral notes with citrusy hop character.",
    flavor_notes: { "hoppy" => 8, "floral" => 9, "citrus" => 7, "bitter" => 6 },
    country: "Vietnam",
    image_url: "https://example.com/jasmine-ipa.jpg"
  },
  {
    name: "Cyclo Imperial Stout",
    brewery: "Pasteur Street Brewing",
    style: "Imperial Stout",
    abv: 8.5,
    description: "Rich imperial stout with Vietnamese coffee and chocolate notes.",
    flavor_notes: { "roasted" => 9, "coffee" => 8, "chocolate" => 7, "sweet" => 5 },
    country: "Vietnam",
    image_url: "https://example.com/cyclo-stout.jpg"
  },
  {
    name: "Pale Ale",
    brewery: "Furbrew",
    style: "Pale Ale",
    abv: 5.0,
    description: "Crisp and refreshing pale ale with tropical fruit notes.",
    flavor_notes: { "hoppy" => 6, "tropical" => 7, "citrus" => 6, "bitter" => 5 },
    country: "Vietnam",
    image_url: "https://example.com/furbrew-pale.jpg"
  },
  {
    name: "Dream Alone IPA",
    brewery: "Heart of Darkness",
    style: "IPA",
    abv: 6.8,
    description: "Bold IPA with intense hop character and tropical fruit flavors.",
    flavor_notes: { "hoppy" => 9, "tropical" => 8, "citrus" => 7, "bitter" => 8 },
    country: "Vietnam",
    image_url: "https://example.com/dream-alone.jpg"
  },
  {
    name: "Kurtz's Insane IPA",
    brewery: "Heart of Darkness",
    style: "IPA",
    abv: 7.2,
    description: "Insanely hoppy IPA with grapefruit and pine notes.",
    flavor_notes: { "hoppy" => 10, "grapefruit" => 8, "pine" => 7, "bitter" => 9 },
    country: "Vietnam",
    image_url: "https://example.com/kurtz-insane.jpg"
  }
]

international_beers = [
  {
    name: "Chimay Blue",
    brewery: "Chimay Brewery",
    style: "Belgian Tripel",
    abv: 9.0,
    description: "Classic Belgian Trappist ale with complex fruity and spicy notes.",
    flavor_notes: { "fruity" => 8, "spicy" => 7, "sweet" => 6, "complex" => 9 },
    country: "Belgium",
    image_url: "https://example.com/chimay-blue.jpg"
  },
  {
    name: "Pliny the Elder",
    brewery: "Russian River Brewing",
    style: "Double IPA",
    abv: 8.0,
    description: "Legendary double IPA with intense hop flavor and citrus notes.",
    flavor_notes: { "hoppy" => 10, "citrus" => 9, "bitter" => 9, "piney" => 8 },
    country: "USA",
    image_url: "https://example.com/pliny-elder.jpg"
  },
  {
    name: "Guinness Draught",
    brewery: "Guinness",
    style: "Irish Stout",
    abv: 4.2,
    description: "Iconic Irish stout with creamy texture and roasted barley flavors.",
    flavor_notes: { "roasted" => 8, "creamy" => 9, "coffee" => 6, "smooth" => 8 },
    country: "Ireland",
    image_url: "https://example.com/guinness.jpg"
  },
  {
    name: "Weihenstephaner Hefeweizen",
    brewery: "Weihenstephaner",
    style: "Hefeweizen",
    abv: 5.4,
    description: "Traditional German wheat beer with banana and clove notes.",
    flavor_notes: { "banana" => 8, "clove" => 7, "wheat" => 9, "smooth" => 8 },
    country: "Germany",
    image_url: "https://example.com/weihenstephaner.jpg"
  },
  {
    name: "Orval",
    brewery: "Orval Brewery",
    style: "Belgian Pale Ale",
    abv: 6.2,
    description: "Unique Belgian ale with wild yeast character and citrus notes.",
    flavor_notes: { "funky" => 8, "citrus" => 7, "dry" => 8, "complex" => 9 },
    country: "Belgium",
    image_url: "https://example.com/orval.jpg"
  }
]

# Create beers
puts "Creating Vietnamese beers..."
vietnamese_beers.each do |beer_data|
  Beer.find_or_create_by(name: beer_data[:name], brewery: beer_data[:brewery]) do |beer|
    beer.assign_attributes(beer_data)
  end
end

puts "Creating international beers..."
international_beers.each do |beer_data|
  Beer.find_or_create_by(name: beer_data[:name], brewery: beer_data[:brewery]) do |beer|
    beer.assign_attributes(beer_data)
  end
end

# Create a sample user for testing
puts "Creating sample user..."
user = User.find_or_create_by(email: "test@brewquest.ai") do |u|
  u.password = "password123"
  u.username = "beer_lover"
  u.location = "Hanoi, Vietnam"
  u.preferences = {
    "favorite_styles" => ["IPA", "Stout"],
    "preferred_abv_range" => { "min" => 5.0, "max" => 8.0 },
    "flavor_preferences" => ["hoppy", "citrus", "roasted"]
  }
  u.points = 100
end

# Create some sample ratings
puts "Creating sample ratings..."
if user.persisted?
  beers = Beer.limit(5)
  beers.each_with_index do |beer, index|
    Rating.find_or_create_by(user: user, beer: beer) do |rating|
      rating.rating = [3, 4, 5, 4, 5][index]
      rating.notes = [
        "Great hoppy flavor!",
        "Smooth and balanced",
        "Amazing complexity",
        "Perfect for Vietnamese weather",
        "Best IPA I've tried"
      ][index]
    end
  end
end

puts "Seed data created successfully!"
puts "Total beers: #{Beer.count}"
puts "Total users: #{User.count}"
puts "Total ratings: #{Rating.count}"
