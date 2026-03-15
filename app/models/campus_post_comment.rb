class CampusPostComment < ApplicationRecord
  belongs_to :campus_post, counter_cache: :comments_count
  belongs_to :user
  belongs_to :parent, class_name: "CampusPostComment", optional: true
  has_many :replies, class_name: "CampusPostComment", foreign_key: :parent_id, dependent: :destroy

  validates :body, presence: true

  scope :root_level, -> { where(parent_id: nil) }
end
