class CreateRecommendations < ActiveRecord::Migration[7.1]
  def change
    create_table :recommendations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :beer, null: false, foreign_key: true
      t.decimal :ai_score
      t.text :reason
      t.datetime :generated_at

      t.timestamps
    end
  end
end
