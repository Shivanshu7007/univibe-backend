class AddAisheMetadataToUniversities < ActiveRecord::Migration[8.1]
  def change
    add_column :universities, :aishe_code, :string
    add_column :universities, :website_url, :string
    add_column :universities, :year_of_establishment, :integer
    add_column :universities, :location_kind, :string
    add_column :universities, :management_type, :string
    add_column :universities, :parent_university_aishe_code, :string
    add_column :universities, :parent_university_name, :string
    add_column :universities, :source_kind, :string

    add_index :universities, :aishe_code, unique: true, where: "aishe_code IS NOT NULL"
    add_index :universities, :source_kind
    add_index :universities, :state_name
  end
end
