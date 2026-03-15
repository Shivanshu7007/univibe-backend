class Swipe < ApplicationRecord
  DIRECTIONS = %w[pass like super_like].freeze

  belongs_to :actor, class_name: "User"
  belongs_to :target, class_name: "User"

  validates :direction, inclusion: { in: DIRECTIONS }
  validates :target_id, uniqueness: { scope: :actor_id }
  validate :cannot_swipe_on_self

  private

  def cannot_swipe_on_self
    errors.add(:target_id, "cannot be the same as actor") if actor_id == target_id
  end
end
