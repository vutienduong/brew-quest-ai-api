class Api::V1::RecommendationsController < ApplicationController
  def index
    @recommendations = test_current_user.recommendations
                                  .includes(:beer)
                                  .order(generated_at: :desc)
                                  .limit(15)

    render_success(
      recommendations: @recommendations.map { |rec| recommendation_json(rec) }
    )
  end

  def create
    # Get available beers for recommendations (mock implementation for demo)
    unrated_beers = Beer.where.not(
      id: test_current_user.ratings.select(:beer_id)
    ).limit(5)
    
    # Create simple recommendations without AI for demo
    saved_recommendations = []
    unrated_beers.each_with_index do |beer, index|
      recommendation = test_current_user.recommendations.create!(
        beer: beer,
        ai_score: (8.0 + (index * 0.2)).round(1), # Mock scores
        reason: generate_mock_reason(beer),
        generated_at: Time.current
      )
      saved_recommendations << recommendation
    end

    # Award points for generating recommendations
    test_current_user.add_points(25, "Generated recommendations")

    render_success(
      recommendations: saved_recommendations.map { |rec| recommendation_json(rec) },
      message: "Generated #{saved_recommendations.count} new recommendations"
    )
  rescue => e
    render_error("Failed to generate recommendations: #{e.message}")
  end

  private

  # Temporary method for testing when authentication is disabled
  def test_current_user
    @test_current_user ||= User.first || User.create!(
      email: 'test@brewquest.ai',
      password: 'password123',
      username: 'Test User',
      location: 'Hanoi, Vietnam',
      preferences: { favorite_styles: ['IPA', 'Stout'] }
    )
  end

  def generate_mock_reason(beer)
    case beer.style
    when 'IPA'
      "Based on your love for hoppy beers, this #{beer.style} should be perfect!"
    when 'Stout'
      "Rich and complex #{beer.style} that matches your taste profile"
    when 'Belgian Tripel'
      "Complex Belgian beer with unique flavors you might enjoy"
    else
      "This #{beer.style} from #{beer.country} offers something new to explore"
    end
  end

  def recommendation_json(recommendation)
    {
      id: recommendation.id,
      beer: {
        id: recommendation.beer.id,
        name: recommendation.beer.name,
        brewery: recommendation.beer.brewery,
        style: recommendation.beer.style,
        abv: recommendation.beer.abv,
        description: recommendation.beer.description,
        image_url: recommendation.beer.image_url,
        average_rating: recommendation.beer.average_rating
      },
      ai_score: recommendation.ai_score,
      reason: recommendation.reason,
      generated_at: recommendation.generated_at
    }
  end
end
