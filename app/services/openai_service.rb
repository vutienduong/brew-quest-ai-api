require 'json'
require_relative '../../lib/brew_quest_openai_client'

class OpenaiService
  def initialize
    env_key = ENV['OPENAI_API_KEY'].to_s.strip
    api_key = env_key.empty? ? Rails.application.credentials.openai_api_key : env_key
    @client = BrewQuestOpenaiClient.new(api_key: api_key)
  end

  # Existing companion calls kept on the same Responses client.
  def generate_beer_recommendations(user, beers_pool)
    prompt = build_recommendation_prompt(user.taste_profile, user.location, beers_pool)
    text = @client.complete('Respond with one JSON object containing a recommendations array.', prompt, max_output_tokens: 1400, json: true)
    decoded = JSON.parse(text)
    decoded.is_a?(Hash) && decoded['recommendations'].is_a?(Array) ? decoded['recommendations'] : []
  rescue JSON::ParserError
    []
  end

  def chat_response(message, user_context = {})
    system_prompt = "You are BrewChat AI, an expert beer assistant. Answer questions about beer, brewing, pairings, and beer culture. Focus on providing helpful, accurate information in a friendly tone. If asked about Vietnamese beer culture, provide specific insights about Vietnam's craft beer scene."
    user_prompt = "User location: #{user_context[:location]}. Question: #{message}"
    @client.complete(system_prompt, user_prompt, max_output_tokens: 900)
  end

  # Flavor Analyzer: called by RatingsController, returns plain text as before.
  def analyze_flavor_preferences(user_ratings)
    ratings_text = user_ratings.map do |rating|
      "#{rating.beer.name} (#{rating.beer.style}): #{rating.rating}/5 - #{rating.notes}"
    end.join(". ")
    prompt = "Analyze these beer ratings and identify taste preferences: #{ratings_text}. Provide a flavor profile summary including preferred styles, flavor notes, and ABV range."

    @client.complete('You summarize beer flavor preferences from the ratings provided.', prompt, max_output_tokens: 900)
  end

  private

  def build_recommendation_prompt(user_profile, location, beers)
    beer_descriptions = beers.map do |beer|
      "ID #{beer.id}: #{beer.name} by #{beer.brewery} (#{beer.style}, #{beer.abv}% ABV) - #{beer.description}"
    end.join(". ")

    "Based on user profile: #{user_profile} and location: #{location}, recommend 5 beers from this list with reasons: #{beer_descriptions}. Return a JSON object containing a recommendations array with beer_id, score (0-1) and reason for each item."
  end

end
