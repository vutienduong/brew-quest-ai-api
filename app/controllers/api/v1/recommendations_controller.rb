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
    # Use AI service to generate Vietnamese-context recommendations
    ai_service = AiService.new
    ai_recommendations = ai_service.generate_beer_recommendations(test_current_user, 5)
    
    # Clear old recommendations for fresh set
    test_current_user.recommendations.destroy_all
    
    # Create recommendations from AI service response
    saved_recommendations = []
    ai_recommendations.each do |ai_rec|
      beer = Beer.find_by(id: ai_rec[:beer_id])
      next unless beer
      
      recommendation = test_current_user.recommendations.create!(
        beer: beer,
        ai_score: ai_rec[:ai_score] || rand(0.7..0.95).round(2),
        reason: ai_rec[:reason] || generate_vietnamese_reason(beer),
        generated_at: Time.current
      )
      saved_recommendations << recommendation
    end

    # If no AI recommendations, fall back to mock system
    if saved_recommendations.empty?
      unrated_beers = Beer.where.not(
        id: test_current_user.ratings.select(:beer_id)
      ).limit(5)
      
      unrated_beers.each do |beer|
        recommendation = test_current_user.recommendations.create!(
          beer: beer,
          ai_score: rand(0.7..0.95).round(2),
          reason: generate_vietnamese_reason(beer),
          generated_at: Time.current
        )
        saved_recommendations << recommendation
      end
    end

    # Award points for generating recommendations
    test_current_user.add_points(25, "Generated recommendations")

    render_success(
      recommendations: saved_recommendations.map { |rec| recommendation_json(rec) },
      message: "Generated #{saved_recommendations.count} new Vietnamese-context recommendations"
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

  def generate_vietnamese_reason(beer)
    case beer.style
    when 'IPA'
      if beer.country == 'Vietnam'
        "Dựa trên sở thích IPA của bạn, #{beer.name} từ #{beer.brewery} sẽ rất phù hợp! Tuyệt vời với đồ nướng Việt Nam."
      else
        "IPA quốc tế này sẽ mang đến trải nghiệm mới cho bạn! Kết hợp tốt với bánh mì cay."
      end
    when 'Stout', 'Porter', 'Imperial Stout'
      if beer.country == 'Vietnam'
        "Bia đen Việt Nam với hương vị đậm đà! Hoàn hảo cho khí hậu se lạnh Hà Nội hoặc với bánh mì pâté."
      else
        "Bia đen phong phú này sẽ tạo trải nghiệm mới. Thử kết hợp với cà phê đen Việt Nam!"
      end
    when 'Pale Ale'
      "Pale Ale nhẹ nhàng này lý tưởng cho thời tiết nóng ẩm Việt Nam. Tuyệt vời với phở hoặc gỏi cuốn!"
    when 'Lager'
      "Lager sảng khoái, hoàn hảo cho khí hậu nhiệt đới! Kết hợp tuyệt vời với hải sản và món ăn nhẹ."
    when 'Belgian Tripel'
      "Bia Bỉ phức tạp này sẽ mở rộng vòng tròn bia của bạn. Thử với các món tráng miệng Việt Nam!"
    else
      "#{beer.style} từ #{beer.country} mang đến hương vị mới lạ cho hành trình khám phá bia của bạn!"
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
        average_rating: recommendation.beer.average_rating,
        food_pairing: recommendation.beer.food_pairing,
        country: recommendation.beer.country
      },
      ai_score: recommendation.ai_score,
      reason: recommendation.reason,
      generated_at: recommendation.generated_at
    }
  end
end
