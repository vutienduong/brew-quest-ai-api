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

# Clear existing data
puts "Clearing existing data..."
Rating.destroy_all
Recommendation.destroy_all
ChatMessage.destroy_all
User.destroy_all
Beer.destroy_all

puts "Creating Vietnamese beers..."

# Pasteur Street Brewing (Saigon)
pasteur_street_beers = [
  {
    name: "Jasmine IPA",
    brewery: "Pasteur Street Brewing",
    style: "IPA",
    abv: 6.8,
    description: "A unique Vietnamese IPA brewed with jasmine flowers, combining hoppy bitterness with floral elegance. Perfect with spicy Vietnamese dishes.",
    flavor_notes: "Floral jasmine, citrus hops, balanced bitterness",
    country: "Vietnam",
    image_url: "jasmine_ipa.jpg",
    food_pairing: "Bánh mì thịt nướng, bún bò Huế"
  },
  {
    name: "Coconut Porter",
    brewery: "Pasteur Street Brewing", 
    style: "Porter",
    abv: 5.8,
    description: "Rich porter with toasted coconut, inspired by Vietnamese tropical flavors. A dessert beer that pairs beautifully with Vietnamese sweets.",
    flavor_notes: "Toasted coconut, chocolate, coffee",
    country: "Vietnam",
    image_url: "coconut_porter.jpg",
    food_pairing: "Chè ba màu, bánh flan"
  },
  {
    name: "Cyclo Imperial Stout",
    brewery: "Pasteur Street Brewing",
    style: "Imperial Stout", 
    abv: 8.5,
    description: "Bold imperial stout aged with Vietnamese coffee beans. Named after Saigon's iconic cyclo (rickshaw).",
    flavor_notes: "Vietnamese coffee, dark chocolate, roasted malt",
    country: "Vietnam",
    image_url: "cyclo_stout.jpg",
    food_pairing: "Bánh mì pâté, thịt nướng"
  }
]

# Heart of Darkness (Saigon)
heart_of_darkness_beers = [
  {
    name: "Dream Alone IPA",
    brewery: "Heart of Darkness Brewery",
    style: "IPA",
    abv: 6.2,
    description: "Flagship IPA with intense hop character and tropical fruit notes. A favorite among Saigon beer lovers.",
    flavor_notes: "Tropical fruits, pine, grapefruit",
    country: "Vietnam", 
    image_url: "dream_alone.jpg",
    food_pairing: "Gỏi cuốn, bánh xèo"
  },
  {
    name: "Kurtz's Insane IPA",
    brewery: "Heart of Darkness Brewery",
    style: "IPA",
    abv: 7.8,
    description: "Double IPA with aggressive hop profile. Named after Colonel Kurtz from Apocalypse Now, filmed in Vietnam.",
    flavor_notes: "Intense hops, citrus, resinous",
    country: "Vietnam",
    image_url: "kurtz_insane.jpg", 
    food_pairing: "Nem nướng, bún chả"
  }
]

# Furbrew (Hanoi)
furbrew_beers = [
  {
    name: "Pale Ale",
    brewery: "Furbrew",
    style: "Pale Ale",
    abv: 5.0,
    description: "Easy-drinking pale ale perfect for Hanoi's bustling beer culture. Light and refreshing for hot summer days.",
    flavor_notes: "Citrus hops, light malt, crisp finish",
    country: "Vietnam",
    image_url: "furbrew_pale.jpg",
    food_pairing: "Phở bò, bún chả Hà Nội"
  }
]

puts "Creating international beers popular in Vietnam..."

# International beers popular in Vietnam
international_beers = [
  {
    name: "Orval Trappist Ale",
    brewery: "Orval Abbey",
    style: "Belgian Tripel",
    abv: 6.2,
    description: "Classic Belgian Trappist ale with complex wild yeast character. Available at premium bars in Ho Chi Minh City.",
    flavor_notes: "Funky yeast, orange peel, spicy",
    country: "Belgium",
    image_url: "orval.jpg",
    food_pairing: "Available at Chill Skybar, Saigon"
  },
  {
    name: "Pilsner Urquell",
    brewery: "Pilsner Urquell Brewery",
    style: "Pilsner",
    abv: 4.4,
    description: "Original Czech pilsner, widely available in Vietnam. Clean and crisp, perfect for tropical climate.",
    flavor_notes: "Saaz hops, crisp, clean finish",
    country: "Czech Republic",
    image_url: "pilsner_urquell.jpg",
    food_pairing: "Widely available in Vietnamese bars"
  },
  {
    name: "Guinness Draught",
    brewery: "Guinness",
    style: "Stout",
    abv: 4.2,
    description: "Iconic Irish stout, popular in Vietnam's expat community. Creamy texture and coffee notes.",
    flavor_notes: "Coffee, cream, roasted barley",
    country: "Ireland", 
    image_url: "guinness.jpg",
    food_pairing: "Available at Irish pubs in Vietnam"
  },
  {
    name: "East West IPA",
    brewery: "East West Brewing",
    style: "IPA",
    abv: 6.5,
    description: "Vietnamese craft brewery collaboration bringing American IPA style to Vietnam with local ingredients.",
    flavor_notes: "Citrus hops, tropical fruits, medium bitterness",
    country: "Vietnam",
    image_url: "east_west_ipa.jpg",
    food_pairing: "Bánh mì ốp la, cơm tấm"
  },
  {
    name: "Highland Lager",
    brewery: "Highland Beverage",
    style: "Lager",
    abv: 4.8,
    description: "Premium Vietnamese lager, lighter alternative to local craft beers. Refreshing in hot weather.",
    flavor_notes: "Clean, crisp, light malt",
    country: "Vietnam",
    image_url: "highland_lager.jpg",
    food_pairing: "Seafood, light Vietnamese dishes"
  }
]

# Create all beers
all_beers = pasteur_street_beers + heart_of_darkness_beers + furbrew_beers + international_beers

all_beers.each do |beer_data|
  Beer.create!(beer_data)
  puts "Created #{beer_data[:name]} by #{beer_data[:brewery]}"
end

puts "Creating sample user..."

# Create test user with Vietnamese context
user = User.create!(
  email: 'test@brewquest.ai',
  password: 'password123',
  username: 'beerexplorer_vn',
  location: 'Ho Chi Minh City, Vietnam',
  preferences: {
    favorite_styles: ['IPA', 'Pale Ale'],
    preferred_abv_range: [5.0, 7.0],
    flavor_preferences: ['hoppy', 'citrusy'],
    vietnamese_food_pairings: true,
    language: 'vi'
  },
  points: 350
)

puts "Creating sample ratings with Vietnamese context..."

# Create ratings focusing on Vietnamese beers
vietnamese_beers = Beer.where(country: 'Vietnam')
ratings_data = [
  { beer: Beer.find_by(name: 'Jasmine IPA'), rating: 3, notes: 'Hương hoa nhài thú vị, hơi đắng nhưng dễ uống' },
  { beer: Beer.find_by(name: 'Cyclo Imperial Stout'), rating: 4, notes: 'Đậm đà, vị cà phê Việt Nam rất hay!' },
  { beer: Beer.find_by(name: 'Pale Ale'), rating: 5, notes: 'Hoàn hảo với phở, nhẹ nhàng và sảng khoái' },
  { beer: Beer.find_by(name: 'Dream Alone IPA'), rating: 4, notes: 'IPA tuyệt vời, tốt nhất ở Sài Gòn' },
  { beer: Beer.find_by(name: "Kurtz's Insane IPA"), rating: 5, notes: 'Cực kỳ đắng nhưng rất cân bằng, love it!' }
]

ratings_data.each do |rating_data|
  if rating_data[:beer]
    Rating.create!(
      user: user,
      beer: rating_data[:beer],
      rating: rating_data[:rating],
      notes: rating_data[:notes]
    )
    puts "Created rating for #{rating_data[:beer].name}"
  end
end

# Create forum posts about Vietnamese beer culture
puts "Creating Vietnamese beer forum content..."

forum_categories = ['Vietnamese Craft Beers', 'Beer Reviews', 'Food Pairings', 'Brewery Events']

vietnamese_forum_posts = [
  {
    title: "Pasteur Street vs Heart of Darkness - Cuộc chiến IPA Sài Gòn",
    content: "Ai cũng biết hai nhà máy bia craft hàng đầu Sài Gòn là Pasteur Street và Heart of Darkness. Theo các bạn, IPA nào ngon hơn? Jasmine IPA vs Dream Alone IPA?",
    category: "Vietnamese Craft Beers",
    author: "beerexplorer_vn"
  },
  {
    title: "Bia gì uống với phở cho ngon?",
    content: "Mới tìm hiểu về food pairing. Các bác cho em hỏi loại bia nào uống với phở bò cho hợp? Em thấy Furbrew Pale Ale ổn, không át vị nước dùng.",
    category: "Food Pairings", 
    author: "beerexplorer_vn"
  },
  {
    title: "Review Coconut Porter - Pasteur Street",
    content: "Vừa thử Coconut Porter của Pasteur Street. Vị dừa nướng rất thơm, không quá ngọt. Uống với chè ba màu cực kỳ hợp! 8.5/10 điểm.",
    category: "Beer Reviews",
    author: "beerexplorer_vn"
  }
]

# Note: We would create these forum posts if we had a ForumPost model
# For now, we'll create them as chat messages to demonstrate Vietnamese context

vietnamese_forum_posts.each do |post_data|
  ChatMessage.create!(
    user: user,
    content: "Forum post: #{post_data[:title]} - #{post_data[:content]}",
    ai_response: "Cảm ơn bạn đã chia sẻ! Đây là góc nhìn rất thú vị về cảnh bia craft Việt Nam.",
    message_timestamp: Time.current
  )
  puts "Created forum content: #{post_data[:title]}"
end

puts "Seed data created successfully!"
puts "Total beers: #{Beer.count}"
puts "Total users: #{User.count}"
puts "Total ratings: #{Rating.count}"
puts "Vietnamese beers: #{Beer.where(country: 'Vietnam').count}"
puts "International beers: #{Beer.where.not(country: 'Vietnam').count}"

# Display beer statistics
puts "\n🍺 Vietnamese Craft Beer Database:"
Beer.where(country: 'Vietnam').each do |beer|
  puts "#{beer.name} (#{beer.brewery}) - #{beer.style} #{beer.abv}% ABV"
  puts "  🥘 Food pairing: #{beer.food_pairing}" if beer.respond_to?(:food_pairing)
end

puts "\n🎯 User Stats:"
puts "Location: #{user.location}"
puts "Points: #{user.points}"
puts "Favorite styles: #{user.preferences['favorite_styles']&.join(', ')}"
puts "Ratings: #{user.ratings.count} beers rated"
