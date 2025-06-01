class Beer < ApplicationRecord
  # Associations
  has_many :ratings, dependent: :destroy
  has_many :recommendations, dependent: :destroy
  has_many :users, through: :ratings

  # Validations
  validates :name, presence: true
  validates :brewery, presence: true
  validates :style, presence: true
  validates :abv, presence: true, numericality: { greater_than: 0, less_than: 100 }
  validates :country, presence: true

  # Scopes
  scope :by_style, ->(style) { where(style: style) }
  scope :by_country, ->(country) { where(country: country) }
  scope :by_abv_range, ->(min, max) { where(abv: min..max) }

  # Calculate average rating
  def average_rating
    ratings.average(:rating)&.round(1) || 0
  end

  # Get flavor profile for AI recommendations
  def flavor_profile
    flavor_notes || {}
  end

  # Check if this is a Vietnamese beer
  def vietnamese?
    country.downcase == 'vietnam'
  end
end
