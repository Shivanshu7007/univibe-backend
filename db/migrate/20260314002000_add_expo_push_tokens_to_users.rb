class AddExpoPushTokensToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :expo_push_tokens, :jsonb, null: false, default: []
  end
end
