class CampusPostLike < ApplicationRecord
  belongs_to :campus_post, counter_cache: :likes_count
  belongs_to :user

  validates :user_id, uniqueness: { scope: :campus_post_id }
end
