class Api::V1::UsersController < ApplicationController
  def show
    render_success(
      user: user_json(test_current_user)
    )
  end

  def update
    if test_current_user.update(user_params)
      render_success(
        user: user_json(test_current_user),
        message: "Profile updated successfully"
      )
    else
      render_error(test_current_user.errors.full_messages.join(", "))
    end
  end

  def dashboard
    # Engagement metrics for gamification
    engagement_stats = {
      total_ratings: test_current_user.ratings.count,
      total_recommendations: test_current_user.recommendations.count,
      total_chat_queries: test_current_user.chat_messages.count,
      total_points: test_current_user.points,
      badges: calculate_badges,
      recent_activity: recent_activity,
      taste_profile: test_current_user.taste_profile
    }

    render_success(
      dashboard: engagement_stats
    )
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

  def user_params
    params.require(:user).permit(:username, :location, preferences: {})
  end

  def user_json(user)
    {
      id: user.id,
      email: user.email,
      username: user.username,
      location: user.location,
      preferences: user.preferences,
      points: user.points,
      created_at: user.created_at
    }
  end

  def calculate_badges
    badges = []
    
    # Rating badges
    rating_count = test_current_user.ratings.count
    badges << { name: "Beer Novice", description: "Rated 1 beer", earned: rating_count >= 1 }
    badges << { name: "Beer Explorer", description: "Rated 5 beers", earned: rating_count >= 5 }
    badges << { name: "Beer Connoisseur", description: "Rated 20 beers", earned: rating_count >= 20 }
    
    # Chat badges
    chat_count = test_current_user.chat_messages.count
    badges << { name: "Curious Drinker", description: "Asked 5 questions", earned: chat_count >= 5 }
    badges << { name: "Beer Scholar", description: "Asked 20 questions", earned: chat_count >= 20 }
    
    # IPA specific badge
    ipa_ratings = test_current_user.ratings.joins(:beer).where(beers: { style: 'IPA' }).count
    badges << { name: "IPA Explorer", description: "Rated 10 IPAs", earned: ipa_ratings >= 10 }

    badges
  end

  def recent_activity
    activities = []
    
    # Recent ratings
    test_current_user.ratings.includes(:beer).order(created_at: :desc).limit(5).each do |rating|
      activities << {
        type: "rating",
        description: "Rated #{rating.beer.name} #{rating.rating}/5",
        timestamp: rating.created_at
      }
    end
    
    # Recent chat messages
    test_current_user.chat_messages.order(message_timestamp: :desc).limit(3).each do |message|
      activities << {
        type: "chat",
        description: "Asked: #{message.content.truncate(50)}",
        timestamp: message.message_timestamp
      }
    end

    activities.sort_by { |a| a[:timestamp] }.reverse.first(10)
  end
end
