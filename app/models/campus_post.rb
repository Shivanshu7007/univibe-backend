class CampusPost < ApplicationRecord
  belongs_to :user
  has_one_attached :image
  has_many :likes, class_name: "CampusPostLike", dependent: :destroy
  has_many :comments, class_name: "CampusPostComment", dependent: :destroy

  validates :tag, :published_at, presence: true
  validate :body_or_image_present

  private

  def body_or_image_present
    return if body.present? || image.attached?

    errors.add(:base, "Post must have text or an image")
  end
end
