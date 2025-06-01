class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Associations
  has_many :ratings, dependent: :destroy
  has_many :recommendations, dependent: :destroy
  has_many :forum_posts, dependent: :destroy
  has_many :chat_messages, dependent: :destroy
  has_many :rated_beers, through: :ratings, source: :beer

  # Validations
  validates :username, presence: true, uniqueness: true
  validates :location, presence: true
  validates :points, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Default values
  after_initialize do |user|
    user.points ||= 0
    user.preferences ||= {}
  end

  # Calculate user's taste profile based on ratings
  def taste_profile
    return {} if ratings.empty?
    
    # This would be enhanced with AI analysis
    {
      avg_rating: ratings.average(:rating),
      total_ratings: ratings.count,
      favorite_styles: rated_beers.group(:style).count.sort_by(&:last).reverse.first(3).to_h,
      preferred_abv_range: {
        min: rated_beers.joins(:ratings).where(ratings: { rating: 4..5 }).minimum(:abv),
        max: rated_beers.joins(:ratings).where(ratings: { rating: 4..5 }).maximum(:abv)
      }
    }
  end

  # Add points for user engagement
  def add_points(amount, reason = nil)
    increment!(:points, amount)
  end
end
