class AddFoodPairingToBeers < ActiveRecord::Migration[7.1]
  def change
    add_column :beers, :food_pairing, :text
  end
end
