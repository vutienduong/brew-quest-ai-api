class CreateBeers < ActiveRecord::Migration[7.1]
  def change
    create_table :beers do |t|
      t.string :name
      t.string :brewery
      t.string :style
      t.decimal :abv
      t.text :description
      t.json :flavor_notes
      t.string :image_url
      t.string :country

      t.timestamps
    end
  end
end
