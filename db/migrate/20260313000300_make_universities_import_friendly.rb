class MakeUniversitiesImportFriendly < ActiveRecord::Migration[8.1]
  def up
    change_column_null :universities, :email_domain, true
    add_column :universities, :institution_type, :string
    add_column :universities, :state_name, :string
    add_column :universities, :district_name, :string
    add_column :universities, :onboarding_enabled, :boolean, null: false, default: false

    remove_index :universities, :email_domain if index_exists?(:universities, :email_domain)
    add_index :universities, :email_domain, unique: true, where: "email_domain IS NOT NULL"

    execute <<~SQL
      UPDATE universities
      SET onboarding_enabled = TRUE
      WHERE email_domain IS NOT NULL
    SQL
  end

  def down
    remove_index :universities, :email_domain if index_exists?(:universities, :email_domain)
    add_index :universities, :email_domain, unique: true

    remove_column :universities, :onboarding_enabled
    remove_column :universities, :district_name
    remove_column :universities, :state_name
    remove_column :universities, :institution_type

    execute <<~SQL
      DELETE FROM universities WHERE email_domain IS NULL
    SQL

    change_column_null :universities, :email_domain, false
  end
end
