class CreateChatMessages < ActiveRecord::Migration[7.1]
  def change
    create_table :chat_messages do |t|
      t.references :user, null: false, foreign_key: true
      t.text :content
      t.text :ai_response
      t.datetime :message_timestamp

      t.timestamps
    end
  end
end
