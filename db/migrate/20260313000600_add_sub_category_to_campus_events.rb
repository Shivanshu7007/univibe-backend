class AddSubCategoryToCampusEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :campus_events, :sub_category, :string
    add_index :campus_events, :sub_category
  end
end
