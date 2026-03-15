class AddDiscoveryPreferencesToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :prefer_same_degree, :boolean, null: false, default: false
    add_column :users, :prefer_same_year, :boolean, null: false, default: false
    add_column :users, :prefer_same_semester, :boolean, null: false, default: false
    add_column :users, :show_active_status, :boolean, null: false, default: true
    add_column :users, :show_me_on_campus, :boolean, null: false, default: true
  end
end
