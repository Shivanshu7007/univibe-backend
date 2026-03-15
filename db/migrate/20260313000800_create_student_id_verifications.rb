class CreateStudentIdVerifications < ActiveRecord::Migration[8.1]
  def change
    create_table :student_id_verifications, id: :uuid do |t|
      t.references :user, null: false, type: :uuid, foreign_key: true
      t.string :status, null: false, default: "submitted"
      t.string :id_card_source, null: false, default: "upload"
      t.string :document_side, null: false, default: "front"
      t.string :review_decision
      t.string :college_name
      t.string :student_name
      t.string :course_name
      t.string :program_enrolled
      t.string :enrollment_number
      t.string :academic_year_label
      t.string :campus_name
      t.string :document_hash
      t.string :image_sha256
      t.decimal :ocr_confidence, precision: 5, scale: 2
      t.integer :fraud_score, null: false, default: 0
      t.integer :auto_flags_count, null: false, default: 0
      t.boolean :manual_review_required, null: false, default: true
      t.jsonb :extracted_fields, null: false, default: {}
      t.jsonb :fraud_signals, null: false, default: []
      t.jsonb :review_metadata, null: false, default: {}
      t.text :review_notes
      t.datetime :submitted_at, null: false
      t.datetime :reviewed_at
      t.datetime :created_at, null: false
      t.datetime :updated_at, null: false
    end

    add_index :student_id_verifications, :status
    add_index :student_id_verifications, :submitted_at
    add_index :student_id_verifications, :document_hash
    add_index :student_id_verifications, :enrollment_number
  end
end
