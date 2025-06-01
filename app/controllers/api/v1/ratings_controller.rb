class Api::V1::RatingsController < ApplicationController
  def index
    @ratings = test_current_user.ratings
                          .includes(:beer)
                          .order(created_at: :desc)

    render_success(
      ratings: @ratings.map { |rating| rating_json(rating) },
      taste_profile: test_current_user.taste_profile
    )
  end

  def create
    @beer = Beer.find(params[:beer_id])
    
    @rating = test_current_user.ratings.build(rating_params)
    @rating.beer = @beer

    if @rating.save
      # TODO: Generate flavor analysis if user has enough ratings (disabled for demo)
      # if test_current_user.ratings.count >= 3
      #   analyze_flavor_preferences
      # end

      render_success(
        rating: rating_json(@rating),
        message: "Beer rated successfully!"
      )
    else
      render_error(@rating.errors.full_messages.join(", "))
    end
  end

  def analyze_preferences
    if test_current_user.ratings.count < 3
      return render_error("Need at least 3 ratings for flavor analysis")
    end

    openai_service = OpenaiService.new
    analysis = openai_service.analyze_flavor_preferences(test_current_user.ratings.includes(:beer))

    render_success(
      analysis: analysis,
      taste_profile: test_current_user.taste_profile
    )
  rescue => e
    render_error("Failed to analyze preferences: #{e.message}")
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

  def rating_params
    params.require(:rating).permit(:rating, :notes)
  end

  def rating_json(rating)
    {
      id: rating.id,
      rating: rating.rating,
      notes: rating.notes,
      created_at: rating.created_at,
      beer: {
        id: rating.beer.id,
        name: rating.beer.name,
        brewery: rating.beer.brewery,
        style: rating.beer.style,
        abv: rating.beer.abv,
        image_url: rating.beer.image_url
      }
    }
  end

  def analyze_flavor_preferences
    # This could be done in a background job for better performance
    openai_service = OpenaiService.new
    openai_service.analyze_flavor_preferences(test_current_user.ratings.includes(:beer))
  end
end
