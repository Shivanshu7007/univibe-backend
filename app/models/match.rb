class Match < ApplicationRecord
  belongs_to :user_a, class_name: "User"
  belongs_to :user_b, class_name: "User"
  has_one :conversation, dependent: :destroy

  enum :status, { active: "active", blocked: "blocked", unmatched: "unmatched" }, validate: true

  validates :matched_at, presence: true
  validate :ordered_users

  scope :for_user, ->(user_id) { where("user_a_id = :id OR user_b_id = :id", id: user_id) }
  scope :active_only, -> { where(status: :active) }

  def other_user(user)
    user_a_id == user.id ? user_b : user_a
  end

  private

  def ordered_users
    return if user_a_id.blank? || user_b_id.blank?

    errors.add(:user_a_id, "must be ordered before user_b_id") if user_a_id > user_b_id
    errors.add(:user_b_id, "must differ from user_a_id") if user_a_id == user_b_id
  end
end
