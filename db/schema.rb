# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_03_15_000100) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.uuid "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
    t.index ["blob_id"], name: "index_active_storage_variant_records_on_blob_id"
  end

  create_table "campus_events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "attendees_count", default: 0, null: false
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.uuid "creator_id"
    t.text "description", null: false
    t.datetime "ends_at"
    t.string "location", null: false
    t.datetime "starts_at", null: false
    t.string "sub_category"
    t.string "title", null: false
    t.uuid "university_id", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_campus_events_on_creator_id"
    t.index ["starts_at"], name: "index_campus_events_on_starts_at"
    t.index ["sub_category"], name: "index_campus_events_on_sub_category"
    t.index ["university_id", "starts_at"], name: "index_campus_events_on_university_id_and_starts_at"
    t.index ["university_id"], name: "index_campus_events_on_university_id"
  end

  create_table "campus_post_comments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "body", null: false
    t.uuid "campus_post_id", null: false
    t.datetime "created_at", null: false
    t.uuid "parent_id"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["campus_post_id", "created_at"], name: "index_campus_post_comments_on_campus_post_id_and_created_at"
    t.index ["campus_post_id"], name: "index_campus_post_comments_on_campus_post_id"
    t.index ["parent_id"], name: "index_campus_post_comments_on_parent_id"
    t.index ["user_id"], name: "index_campus_post_comments_on_user_id"
  end

  create_table "campus_post_likes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "campus_post_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["campus_post_id", "user_id"], name: "index_campus_post_likes_on_campus_post_id_and_user_id", unique: true
    t.index ["campus_post_id"], name: "index_campus_post_likes_on_campus_post_id"
    t.index ["user_id"], name: "index_campus_post_likes_on_user_id"
  end

  create_table "campus_posts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "body", null: false
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.integer "likes_count", default: 0, null: false
    t.datetime "published_at", null: false
    t.string "tag", default: "Campus Life", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["published_at"], name: "index_campus_posts_on_published_at"
    t.index ["user_id"], name: "index_campus_posts_on_user_id"
  end

  create_table "conversations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "last_message_at"
    t.uuid "match_id", null: false
    t.datetime "updated_at", null: false
    t.index ["match_id"], name: "index_conversations_on_match_id", unique: true
  end

  create_table "event_attendances", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "campus_event_id", null: false
    t.datetime "created_at", null: false
    t.string "status", default: "going", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["campus_event_id", "user_id"], name: "index_event_attendances_on_campus_event_id_and_user_id", unique: true
    t.index ["campus_event_id"], name: "index_event_attendances_on_campus_event_id"
    t.index ["user_id"], name: "index_event_attendances_on_user_id"
  end

  create_table "matches", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "matched_at", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_a_id", null: false
    t.uuid "user_b_id", null: false
    t.index ["user_a_id", "user_b_id"], name: "index_matches_on_user_a_id_and_user_b_id", unique: true
    t.index ["user_a_id"], name: "index_matches_on_user_a_id"
    t.index ["user_b_id"], name: "index_matches_on_user_b_id"
  end

  create_table "messages", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "body", null: false
    t.uuid "conversation_id", null: false
    t.datetime "created_at", null: false
    t.datetime "read_at"
    t.uuid "sender_id", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id", "created_at"], name: "index_messages_on_conversation_id_and_created_at"
    t.index ["conversation_id"], name: "index_messages_on_conversation_id"
    t.index ["sender_id"], name: "index_messages_on_sender_id"
  end

  create_table "reports", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "notes"
    t.string "reason", null: false
    t.uuid "reportable_id", null: false
    t.string "reportable_type", null: false
    t.uuid "reporter_id", null: false
    t.string "status", default: "open", null: false
    t.datetime "updated_at", null: false
    t.index ["reportable_type", "reportable_id"], name: "index_reports_on_reportable_type_and_reportable_id"
    t.index ["reporter_id"], name: "index_reports_on_reporter_id"
  end

  create_table "student_id_verifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "academic_year_label"
    t.integer "auto_flags_count", default: 0, null: false
    t.string "campus_name"
    t.string "college_name"
    t.string "course_name"
    t.datetime "created_at", null: false
    t.string "date_of_birth"
    t.string "document_hash"
    t.string "document_side", default: "front", null: false
    t.string "enrollment_number"
    t.jsonb "extracted_fields", default: {}, null: false
    t.integer "fraud_score", default: 0, null: false
    t.jsonb "fraud_signals", default: [], null: false
    t.string "id_card_source", default: "upload", null: false
    t.string "image_sha256"
    t.boolean "manual_review_required", default: true, null: false
    t.decimal "ocr_confidence", precision: 5, scale: 2
    t.string "program_enrolled"
    t.string "review_decision"
    t.jsonb "review_metadata", default: {}, null: false
    t.text "review_notes"
    t.datetime "reviewed_at"
    t.string "status", default: "submitted", null: false
    t.string "student_name"
    t.datetime "submitted_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["document_hash"], name: "index_student_id_verifications_on_document_hash"
    t.index ["enrollment_number"], name: "index_student_id_verifications_on_enrollment_number"
    t.index ["status"], name: "index_student_id_verifications_on_status"
    t.index ["submitted_at"], name: "index_student_id_verifications_on_submitted_at"
    t.index ["user_id"], name: "index_student_id_verifications_on_user_id"
  end

  create_table "swipes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "actor_id", null: false
    t.datetime "created_at", null: false
    t.string "direction", null: false
    t.uuid "target_id", null: false
    t.datetime "updated_at", null: false
    t.index ["actor_id", "target_id"], name: "index_swipes_on_actor_id_and_target_id", unique: true
    t.index ["actor_id"], name: "index_swipes_on_actor_id"
    t.index ["target_id"], name: "index_swipes_on_target_id"
  end

  create_table "universities", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "aishe_code"
    t.string "campus_tier"
    t.string "country_code", default: "US", null: false
    t.datetime "created_at", null: false
    t.string "district_name"
    t.string "email_domain"
    t.string "institution_type"
    t.string "location_kind"
    t.string "management_type"
    t.string "name", null: false
    t.boolean "onboarding_enabled", default: false, null: false
    t.string "parent_university_aishe_code"
    t.string "parent_university_name"
    t.boolean "priority_enabled", default: false, null: false
    t.string "slug", null: false
    t.string "source_kind"
    t.string "state_name"
    t.datetime "updated_at", null: false
    t.string "website_url"
    t.integer "year_of_establishment"
    t.index ["aishe_code"], name: "index_universities_on_aishe_code", unique: true, where: "(aishe_code IS NOT NULL)"
    t.index ["campus_tier"], name: "index_universities_on_campus_tier"
    t.index ["email_domain"], name: "index_universities_on_email_domain", unique: true, where: "(email_domain IS NOT NULL)"
    t.index ["priority_enabled"], name: "index_universities_on_priority_enabled"
    t.index ["slug"], name: "index_universities_on_slug", unique: true
    t.index ["source_kind"], name: "index_universities_on_source_kind"
    t.index ["state_name"], name: "index_universities_on_state_name"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "academic_year"
    t.string "account_status", default: "active", null: false
    t.integer "age"
    t.string "avatar_url"
    t.text "bio"
    t.datetime "created_at", null: false
    t.date "date_of_birth"
    t.string "degree_name"
    t.string "email", null: false
    t.jsonb "expo_push_tokens", default: [], null: false
    t.string "full_name"
    t.jsonb "interests", default: [], null: false
    t.datetime "last_active_at"
    t.string "major"
    t.boolean "onboarding_completed", default: false, null: false
    t.string "password_digest"
    t.jsonb "photo_urls", default: [], null: false
    t.boolean "prefer_same_degree", default: false, null: false
    t.boolean "prefer_same_semester", default: false, null: false
    t.boolean "prefer_same_year", default: false, null: false
    t.string "role", default: "student", null: false
    t.string "semester"
    t.boolean "show_active_status", default: true, null: false
    t.boolean "show_me_on_campus", default: true, null: false
    t.integer "trust_score", default: 50, null: false
    t.uuid "university_id", null: false
    t.datetime "updated_at", null: false
    t.string "verification_status", default: "pending", null: false
    t.datetime "verified_at"
    t.index ["account_status"], name: "index_users_on_account_status"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["university_id"], name: "index_users_on_university_id"
  end

  create_table "verification_codes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "code_digest", null: false
    t.datetime "consumed_at"
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.datetime "expires_at", null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "purpose", default: "signup", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_verification_codes_on_email"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "campus_events", "universities"
  add_foreign_key "campus_events", "users", column: "creator_id"
  add_foreign_key "campus_post_comments", "campus_post_comments", column: "parent_id"
  add_foreign_key "campus_post_comments", "campus_posts"
  add_foreign_key "campus_post_comments", "users"
  add_foreign_key "campus_post_likes", "campus_posts"
  add_foreign_key "campus_post_likes", "users"
  add_foreign_key "campus_posts", "users"
  add_foreign_key "conversations", "matches"
  add_foreign_key "event_attendances", "campus_events"
  add_foreign_key "event_attendances", "users"
  add_foreign_key "matches", "users", column: "user_a_id"
  add_foreign_key "matches", "users", column: "user_b_id"
  add_foreign_key "messages", "conversations"
  add_foreign_key "messages", "users", column: "sender_id"
  add_foreign_key "reports", "users", column: "reporter_id"
  add_foreign_key "student_id_verifications", "users"
  add_foreign_key "swipes", "users", column: "actor_id"
  add_foreign_key "swipes", "users", column: "target_id"
  add_foreign_key "users", "universities"
end
