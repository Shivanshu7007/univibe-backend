class AddPriorityFlagsToUniversities < ActiveRecord::Migration[8.1]
  def change
    add_column :universities, :campus_tier, :string
    add_column :universities, :priority_enabled, :boolean, null: false, default: false

    add_index :universities, :campus_tier
    add_index :universities, :priority_enabled
  end
end
