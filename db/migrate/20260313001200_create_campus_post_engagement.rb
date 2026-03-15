class CreateCampusPostEngagement < ActiveRecord::Migration[8.1]
  def change
    create_table :campus_post_likes, id: :uuid do |t|
      t.references :campus_post, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid

      t.timestamps
    end

    add_index :campus_post_likes, [:campus_post_id, :user_id], unique: true

    create_table :campus_post_comments, id: :uuid do |t|
      t.references :campus_post, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :parent, foreign_key: { to_table: :campus_post_comments }, type: :uuid
      t.text :body, null: false

      t.timestamps
    end

    add_index :campus_post_comments, [:campus_post_id, :created_at]
  end
end
