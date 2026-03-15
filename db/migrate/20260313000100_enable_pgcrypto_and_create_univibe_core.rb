class EnablePgcryptoAndCreateUnivibeCore < ActiveRecord::Migration[8.1]
  def change
    enable_extension "pgcrypto"

    create_table :universities, id: :uuid do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :email_domain, null: false
      t.string :country_code, null: false, default: "US"
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :universities, :slug, unique: true
    add_index :universities, :email_domain, unique: true

    create_table :users, id: :uuid do |t|
      t.references :university, null: false, foreign_key: true, type: :uuid
      t.string :email, null: false
      t.string :password_digest
      t.string :full_name
      t.integer :age
      t.string :major
      t.string :academic_year
      t.text :bio
      t.string :avatar_url
      t.jsonb :photo_urls, null: false, default: []
      t.jsonb :interests, null: false, default: []
      t.string :verification_status, null: false, default: "pending"
      t.datetime :verified_at
      t.boolean :onboarding_completed, null: false, default: false
      t.integer :trust_score, null: false, default: 50
      t.datetime :last_active_at
      t.string :role, null: false, default: "student"
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :verification_codes, id: :uuid do |t|
      t.string :email, null: false
      t.string :code_digest, null: false
      t.datetime :expires_at, null: false
      t.datetime :consumed_at
      t.string :purpose, null: false, default: "signup"
      t.jsonb :metadata, null: false, default: {}
      t.timestamps
    end
    add_index :verification_codes, :email

    create_table :swipes, id: :uuid do |t|
      t.references :actor, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.references :target, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.string :direction, null: false
      t.timestamps
    end
    add_index :swipes, %i[actor_id target_id], unique: true

    create_table :matches, id: :uuid do |t|
      t.references :user_a, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.references :user_b, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.string :status, null: false, default: "active"
      t.datetime :matched_at, null: false
      t.timestamps
    end
    add_index :matches, %i[user_a_id user_b_id], unique: true

    create_table :conversations, id: :uuid do |t|
      t.references :match, null: false, foreign_key: true, type: :uuid, index: false
      t.datetime :last_message_at
      t.timestamps
    end
    add_index :conversations, :match_id, unique: true

    create_table :messages, id: :uuid do |t|
      t.references :conversation, null: false, foreign_key: true, type: :uuid
      t.references :sender, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.text :body, null: false
      t.datetime :read_at
      t.timestamps
    end
    add_index :messages, %i[conversation_id created_at]

    create_table :campus_posts, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.text :body, null: false
      t.string :tag, null: false, default: "Campus Life"
      t.integer :likes_count, null: false, default: 0
      t.integer :comments_count, null: false, default: 0
      t.datetime :published_at, null: false
      t.timestamps
    end
    add_index :campus_posts, :published_at

    create_table :campus_events, id: :uuid do |t|
      t.references :creator, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.string :title, null: false
      t.text :description, null: false
      t.string :category, null: false
      t.string :location, null: false
      t.datetime :starts_at, null: false
      t.datetime :ends_at
      t.integer :attendees_count, null: false, default: 0
      t.timestamps
    end
    add_index :campus_events, :starts_at

    create_table :event_attendances, id: :uuid do |t|
      t.references :campus_event, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string :status, null: false, default: "going"
      t.timestamps
    end
    add_index :event_attendances, %i[campus_event_id user_id], unique: true

    create_table :reports, id: :uuid do |t|
      t.references :reporter, null: false, foreign_key: { to_table: :users }, type: :uuid
      t.string :reportable_type, null: false
      t.uuid :reportable_id, null: false
      t.string :reason, null: false
      t.string :status, null: false, default: "open"
      t.text :notes
      t.timestamps
    end
    add_index :reports, %i[reportable_type reportable_id]
  end
end
