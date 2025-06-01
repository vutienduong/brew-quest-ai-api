class Rating < ApplicationRecord
  belongs_to :user
  belongs_to :beer

  # Validations
  validates :rating, presence: true, 
            numericality: { in: 1..5, message: "must be between 1 and 5" }
  validates :user_id, uniqueness: { scope: :beer_id, 
                                   message: "has already rated this beer" }

  # Callbacks
  after_create :award_points_to_user

  private

  def award_points_to_user
    user.add_points(50, "Beer rating")
  end
end
