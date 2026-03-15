class User < ApplicationRecord
  has_secure_password validations: false

  belongs_to :university
  has_one_attached :profile_image
  has_many :sent_swipes, class_name: "Swipe", foreign_key: :actor_id, dependent: :destroy
  has_many :received_swipes, class_name: "Swipe", foreign_key: :target_id, dependent: :destroy
  has_many :matches_as_a, class_name: "Match", foreign_key: :user_a_id, dependent: :destroy
  has_many :matches_as_b, class_name: "Match", foreign_key: :user_b_id, dependent: :destroy
  has_many :sent_messages, class_name: "Message", foreign_key: :sender_id, dependent: :destroy
  has_many :campus_posts, dependent: :destroy
  has_many :campus_post_likes, dependent: :destroy
  has_many :campus_post_comments, dependent: :destroy
  has_many :created_events, class_name: "CampusEvent", foreign_key: :creator_id, dependent: :destroy
  has_many :event_attendances, dependent: :destroy
  has_many :reports, class_name: "Report", foreign_key: :reporter_id, dependent: :destroy
  has_many :student_id_verifications, dependent: :destroy

  enum :verification_status, { pending: "pending", verified: "verified", rejected: "rejected" }, validate: true
  enum :role, { student: "student", moderator: "moderator", admin: "admin", event_manager: "event_manager" }, validate: true
  enum :account_status, { active: "active", deactivated: "deactivated" }, validate: true

  scope :students_only, -> { where(role: "student") }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, if: -> { password_digest.blank? }
  validates :full_name, presence: true, if: :onboarding_completed?
  validates :trust_score, inclusion: { in: 0..100 }
  validates :interests, presence: true, if: :onboarding_completed?
  validate :profile_requirements_for_completed_onboarding
  validate :bio_within_word_limit

  before_validation :sync_age_from_date_of_birth

  def matches
    Match.where("user_a_id = :id OR user_b_id = :id", id:)
  end

  def conversation_ids
    Conversation.joins(:match).where(matches: { id: matches.select(:id) }).pluck(:id)
  end

  def latest_student_id_verification
    student_id_verifications.latest_first.first
  end

  def admin_panel_access?
    admin? || moderator? || event_manager?
  end

  def active_for_sign_in?
    active?
  end

  def full_admin_access?
    admin? || moderator?
  end

  def admin_role_label
    return "Admin" if admin?
    return "Sub-admin" if event_manager?
    return "Moderator" if moderator?

    role.to_s.humanize
  end

  def admin_scope_label
    return "Full backend control" if admin?
    return "Events only" if event_manager?
    return "Moderation" if moderator?

    "-"
  end

  def register_expo_push_token!(token)
    normalized = token.to_s.strip
    return if normalized.blank?

    update!(expo_push_tokens: (expo_push_tokens + [normalized]).uniq)
  end

  def unregister_expo_push_token!(token)
    normalized = token.to_s.strip
    return if normalized.blank?

    update!(expo_push_tokens: expo_push_tokens - [normalized])
  end

  private

  def profile_requirements_for_completed_onboarding
    return unless onboarding_completed?

    errors.add(:profile_image, "must be uploaded") unless profile_image.attached?
    errors.add(:date_of_birth, "can't be blank") if date_of_birth.blank?
    errors.add(:major, "can't be blank") if major.blank?
    errors.add(:degree_name, "can't be blank") if degree_name.blank?
    errors.add(:academic_year, "can't be blank") if academic_year.blank?
    errors.add(:semester, "can't be blank") if semester.blank?
  end

  def bio_within_word_limit
    return if bio.blank?

    word_count = bio.to_s.scan(/\b[\p{L}\p{N}'-]+\b/u).size
    errors.add(:bio, "must be 200 words or fewer") if word_count > 200
  end

  def sync_age_from_date_of_birth
    return if date_of_birth.blank?

    today = Date.current
    self.age = today.year - date_of_birth.year
    self.age -= 1 if today.yday < date_of_birth.yday
  end
end
