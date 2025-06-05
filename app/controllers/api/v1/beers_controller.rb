class Api::V1::BeersController < ApplicationController
  before_action :set_beer, only: [:show]

  def index
    @beers = Beer.all
    
    # Apply filters
    @beers = @beers.by_style(params[:style]) if params[:style].present?
    @beers = @beers.by_country(params[:country]) if params[:country].present?
    @beers = @beers.by_abv_range(params[:min_abv], params[:max_abv]) if params[:min_abv].present? && params[:max_abv].present?
    
    # Search by name or brewery
    if params[:search].present?
      @beers = @beers.where("name ILIKE ? OR brewery ILIKE ?", "%#{params[:search]}%", "%#{params[:search]}%")
    end
    
    # Pagination
    page = params[:page]&.to_i || 1
    per_page = params[:per_page]&.to_i || 20
    @beers = @beers.offset((page - 1) * per_page).limit(per_page)

    render_success(
      beers: @beers.map { |beer| beer_json(beer) },
      pagination: {
        page: page,
        per_page: per_page,
        total: Beer.count
      }
    )
  end

  def show
    render_success(beer: beer_json(@beer))
  end

  private

  def set_beer
    @beer = Beer.find(params[:id])
  end

  def beer_json(beer)
    {
      id: beer.id,
      name: beer.name,
      brewery: beer.brewery,
      style: beer.style,
      abv: beer.abv,
      description: beer.description,
      flavor_notes: beer.flavor_notes,
      image_url: beer.image_url,
      country: beer.country,
      food_pairing: beer.food_pairing,
      average_rating: beer.average_rating,
      ratings_count: beer.ratings.count,
      vietnamese: beer.vietnamese?
    }
  end
end
