class ScopeCampusEventsToUniversity < ActiveRecord::Migration[8.1]
  def change
    add_reference :campus_events, :university, type: :uuid, null: true, foreign_key: true

    reversible do |dir|
      dir.up do
        execute <<~SQL
          UPDATE campus_events
          SET university_id = users.university_id
          FROM users
          WHERE campus_events.creator_id = users.id
        SQL
      end
    end

    change_column_null :campus_events, :creator_id, true
    change_column_null :campus_events, :university_id, false
    add_index :campus_events, %i[university_id starts_at]
  end
end
