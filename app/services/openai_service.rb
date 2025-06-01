class OpenaiService
  def initialize
    @client = OpenAI::Client.new(access_token: Rails.application.credentials.openai_api_key)
  end

  # BrewMatch AI: Generate personalized beer recommendations
  def generate_beer_recommendations(user, beers_pool)
    user_profile = user.taste_profile
    location = user.location
    
    prompt = build_recommendation_prompt(user_profile, location, beers_pool)
    
    response = @client.chat(
      parameters: {
        model: "gpt-3.5-turbo",
        messages: [{ role: "user", content: prompt }],
        max_tokens: 500,
        temperature: 0.7
      }
    )

    parse_recommendation_response(response)
  end

  # BrewChat AI: Respond to beer-related queries
  def chat_response(message, user_context = {})
    system_prompt = "You are BrewChat AI, an expert beer assistant. Answer questions about beer, brewing, pairings, and beer culture. Focus on providing helpful, accurate information in a friendly tone. If asked about Vietnamese beer culture, provide specific insights about Vietnam's craft beer scene."
    
    user_prompt = "User location: #{user_context[:location]}. Question: #{message}"
    
    response = @client.chat(
      parameters: {
        model: "gpt-3.5-turbo",
        messages: [
          { role: "system", content: system_prompt },
          { role: "user", content: user_prompt }
        ],
        max_tokens: 300,
        temperature: 0.8
      }
    )

    response.dig("choices", 0, "message", "content")
  end

  # Flavor Analyzer: Analyze user taste preferences
  def analyze_flavor_preferences(user_ratings)
    ratings_text = user_ratings.map do |rating|
      "#{rating.beer.name} (#{rating.beer.style}): #{rating.rating}/5 - #{rating.notes}"
    end.join(". ")

    prompt = "Analyze these beer ratings and identify taste preferences: #{ratings_text}. Provide a flavor profile summary including preferred styles, flavor notes, and ABV range."

    response = @client.chat(
      parameters: {
        model: "gpt-3.5-turbo",
        messages: [{ role: "user", content: prompt }],
        max_tokens: 200,
        temperature: 0.6
      }
    )

    response.dig("choices", 0, "message", "content")
  end

  private

  def build_recommendation_prompt(user_profile, location, beers)
    beer_descriptions = beers.map do |beer|
      "#{beer.name} by #{beer.brewery} (#{beer.style}, #{beer.abv}% ABV) - #{beer.description}"
    end.join(". ")

    "Based on user profile: #{user_profile} and location: #{location}, recommend 5 beers from this list with reasons: #{beer_descriptions}. Format as JSON with beer_id, score (0-1), and reason."
  end

  def parse_recommendation_response(response)
    content = response.dig("choices", 0, "message", "content")
    # Parse the JSON response and extract recommendations
    begin
      JSON.parse(content)
    rescue JSON::ParserError
      []
    end
  end
end 