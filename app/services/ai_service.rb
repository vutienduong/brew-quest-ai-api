class AiService
  include HTTParty
  base_uri 'https://api.openai.com/v1'

  def initialize
    @api_key = ENV['OPENAI_API_KEY']
    @headers = {
      'Authorization' => "Bearer #{@api_key}",
      'Content-Type' => 'application/json'
    }
  end

  def generate_beer_recommendations(user, count = 5)
    return mock_recommendations(user, count) unless @api_key

    prompt = build_recommendation_prompt(user)
    
    response = self.class.post('/chat/completions', {
      headers: @headers,
      body: {
        model: 'gpt-4',
        messages: [
          {
            role: 'system',
            content: system_prompt_for_recommendations
          },
          {
            role: 'user', 
            content: prompt
          }
        ],
        max_tokens: 1000,
        temperature: 0.7
      }.to_json
    })

    if response.success?
      # puts "Response: #{response.parsed_response}"
      parse_recommendation_response(response.parsed_response)
    else
      mock_recommendations(user, count)
    end
  end

  def generate_chat_response(message, user = nil)
    return mock_chat_response(message) unless @api_key

    response = self.class.post('/chat/completions', {
      headers: @headers,
      body: {
        model: 'gpt-4',
        messages: [
          {
            role: 'system',
            content: system_prompt_for_chat
          },
          {
            role: 'user',
            content: message
          }
        ],
        max_tokens: 500,
        temperature: 0.8
      }.to_json
    })

    if response.success?
      response.parsed_response.dig('choices', 0, 'message', 'content')
    else
      mock_chat_response(message)
    end
  end

  def analyze_taste_preferences(ratings)
    return mock_taste_analysis(ratings) unless @api_key

    prompt = build_taste_analysis_prompt(ratings)
    
    response = self.class.post('/chat/completions', {
      headers: @headers,
      body: {
        model: 'gpt-4',
        messages: [
          {
            role: 'system',
            content: system_prompt_for_taste_analysis
          },
          {
            role: 'user',
            content: prompt
          }
        ],
        max_tokens: 300,
        temperature: 0.6
      }.to_json
    })

    if response.success?
      response.parsed_response.dig('choices', 0, 'message', 'content')
    else
      mock_taste_analysis(ratings)
    end
  end

  private

  def system_prompt_for_recommendations
    <<~PROMPT
      You are BrewMatch AI, an expert beer sommelier specializing in Vietnamese craft beer and international selections. 
      
      Context:
      - Focus on Vietnamese craft breweries like Pasteur Street, Heart of Darkness, Furbrew
      - Consider Vietnamese food pairings (phở, bánh mì, bún chả)
      - Include both local and international beer recommendations
      - Provide cultural context for beer choices in Vietnam
      
      Generate beer recommendations with:
      1. Beer name and brewery
      2. Style and ABV
      3. Flavor profile
      4. Vietnamese food pairing suggestion
      5. Reason for recommendation
      6. AI confidence score (0.1-1.0)
      
      Respond in JSON format with an array of recommendations.
    PROMPT
  end

  def system_prompt_for_chat
    <<~PROMPT
      You are BrewChat AI, a knowledgeable beer expert with deep knowledge of Vietnamese craft beer scene.
      
      Guidelines:
      - Provide accurate information about Vietnamese breweries (Pasteur Street, Heart of Darkness, Furbrew)
      - Suggest Vietnamese food pairings when relevant
      - Include cultural context about beer drinking in Vietnam
      - Support both English and Vietnamese responses
      - Mention local beer festivals like Oktoberfest Vietnam
      - Be conversational and helpful
      
      If asked about Vietnamese craft beer, include specific brewery information and local context.
      For general beer questions, provide educational and practical advice.
    PROMPT
  end

  def system_prompt_for_taste_analysis
    <<~PROMPT
      You are an AI taste profiler analyzing a user's beer rating history to understand their preferences.
      
      Based on the ratings provided:
      1. Identify preferred beer styles
      2. Determine flavor preferences (hoppy, malty, fruity, etc.)
      3. Suggest improvement areas
      4. Include Vietnamese beer context when relevant
      
      Provide a concise analysis focusing on actionable insights for better beer recommendations.
    PROMPT
  end

  def build_recommendation_prompt(user)
    ratings = user.ratings.includes(:beer).limit(10)
    location = user.location || "Vietnam"
    
    prompt = "User location: #{location}\n"
    
    if ratings.any?
      prompt += "Recent ratings:\n"
      ratings.each do |rating|
        prompt += "- #{rating.beer.name} (#{rating.beer.style}): #{rating.rating}/5\n"
      end
    end
    
    prompt += "\nGenerate 5 personalized beer recommendations with Vietnamese cultural context."
    prompt
  end

  def build_taste_analysis_prompt(ratings)
    return "No ratings to analyze." if ratings.empty?
    
    prompt = "Analyze these beer ratings:\n"
    ratings.each do |rating|
      beer = rating.beer
      prompt += "- #{beer.name} (#{beer.style}, #{beer.abv}% ABV): #{rating.rating}/5"
      prompt += " - #{rating.notes}" if rating.notes.present?
      prompt += "\n"
    end
    
    prompt += "\nProvide taste preference analysis."
    prompt
  end

  def parse_recommendation_response(response)
    content = response.dig('choices', 0, 'message', 'content')
    return [] unless content
    
    # Try to parse JSON response
    begin
      JSON.parse(content)
    rescue JSON::ParserError
      []
    end
  end

  def mock_recommendations(user, count)
    beers = Beer.limit(count).map do |beer|
      {
        beer_id: beer.id,
        beer_name: beer.name,
        brewery: beer.brewery,
        style: beer.style,
        abv: beer.abv,
        reason: vietnamese_pairing_reason(beer),
        ai_score: rand(0.7..0.95).round(2),
        vietnamese_context: vietnamese_context_for_beer(beer)
      }
    end
    beers
  end

  def mock_chat_response(message)
    vietnamese_keywords = ['việt nam', 'vietnam', 'pasteur', 'heart of darkness', 'furbrew', 'phở', 'bánh mì', 'bún chả']
    
    if vietnamese_keywords.any? { |keyword| message.downcase.include?(keyword) }
      vietnamese_beer_response(message)
    else
      general_beer_response(message)
    end
  end

  def mock_taste_analysis(ratings)
    return "Bạn chưa có đủ đánh giá để phân tích sở thích. Hãy thử đánh giá thêm một số loại bia!" if ratings.empty?
    
    styles = ratings.map { |r| r.beer.style }.tally
    avg_rating = ratings.average(:rating).round(1)
    
    analysis = "Phân tích sở thích bia của bạn:\n\n"
    analysis += "🍺 Điểm trung bình: #{avg_rating}/5\n"
    analysis += "🎯 Phong cách yêu thích: #{styles.max_by(&:last)&.first}\n"
    
    if styles.key?('IPA')
      analysis += "🌿 Bạn thích vị đắng của hoa bia - thử Pasteur Street Jasmine IPA!\n"
    end
    
    analysis += "\n💡 Gợi ý: Hãy thử kết hợp với món ăn Việt Nam như #{['phở', 'bánh mì', 'bún chả'].sample}!"
    
    analysis
  end

  def vietnamese_pairing_reason(beer)
    pairings = {
      'IPA' => 'Tuyệt vời với bánh mì - vị đắng cân bằng với thịt nướng',
      'Pale Ale' => 'Hoàn hảo với phở - nhẹ nhàng không át đi hương vị nước dùng',
      'Stout' => 'Tốt nhất với đồ nướng BBQ - vị đậm đà bổ sung cho thịt nướng',
      'Lager' => 'Lý tưởng cho thời tiết nóng ẩm Việt Nam - giải khát tuyệt vời'
    }
    
    pairings[beer.style] || 'Một lựa chọn tuyệt vời cho khí hậu nhiệt đới Việt Nam'
  end

  def vietnamese_context_for_beer(beer)
    vietnamese_breweries = ['Pasteur Street', 'Heart of Darkness', 'Furbrew']
    
    if vietnamese_breweries.any? { |brewery| beer.brewery.include?(brewery) }
      "🇻🇳 Nhà máy bia craft Việt Nam nổi tiếng"
    else
      "🌍 Bia quốc tế được yêu thích tại Việt Nam"
    end
  end

  def vietnamese_beer_response(message)
    if message.downcase.include?('pasteur street')
      "Pasteur Street Brewing là một trong những nhà máy bia craft hàng đầu Việt Nam! Họ nổi tiếng với Jasmine IPA và Coconut Porter. Cả hai đều tuyệt vời với đồ ăn Việt Nam. Bạn đã thử loại nào chưa?"
    elsif message.downcase.include?('heart of darkness')
      "Heart of Darkness là nhà máy bia craft tuyệt vời ở Việt Nam! Dream Alone IPA của họ rất nổi tiếng, vị đắng cân bằng hoàn hảo. Tôi khuyên bạn nên thử với bánh mì thịt nướng!"
    elsif message.downcase.include?('phở')
      "Với phở, tôi khuyên bạn nên chọn bia nhẹ như Pale Ale hoặc Lager. Furbrew Pale Ale hoặc một lager Việt Nam nhẹ sẽ không át đi hương vị tinh tế của nước dùng phở!"
    else
      "Cảnh bia craft Việt Nam đang phát triển mạnh mẽ! Pasteur Street, Heart of Darkness, và Furbrew là những cái tên hàng đầu. Bạn muốn biết điều gì cụ thể về bia Việt Nam?"
    end
  end

  def general_beer_response(message)
    if message.downcase.include?('ipa')
      "IPA (India Pale Ale) is known for its hoppy, bitter flavor profile. The hop character can range from citrusy and fruity to piney and resinous. Great with spicy foods!"
    elsif message.downcase.include?('stout')
      "Stouts are dark, rich beers with flavors of coffee, chocolate, and sometimes vanilla. They pair wonderfully with desserts or hearty meals."
    else
      "I'd be happy to help you learn more about beer! What specific aspect are you curious about - styles, brewing process, food pairings, or recommendations?"
    end
  end
end 