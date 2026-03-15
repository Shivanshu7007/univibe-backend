class AddSemesterToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :semester, :string
  end
end
