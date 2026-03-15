class CampusEvent < ApplicationRecord
  CATEGORY_CONFIG = YAML.load_file(Rails.root.join("config/event_categories.yml")).fetch("event_categories").index_by { |entry| entry.fetch("category") }.transform_values { |entry| entry.fetch("sub_categories") }.freeze

  belongs_to :creator, class_name: "User", optional: true
  belongs_to :university
  has_many :event_attendances, dependent: :destroy

  validates :title, :description, :category, :sub_category, :location, :starts_at, :university, presence: true
  validates :category, inclusion: { in: CATEGORY_CONFIG.keys }
  validate :sub_category_belongs_to_category

  def self.category_options
    CATEGORY_CONFIG
  end

  private

  def sub_category_belongs_to_category
    return if category.blank? || sub_category.blank?

    allowed = CATEGORY_CONFIG[category] || []
    errors.add(:sub_category, "is not valid for the selected category") unless allowed.include?(sub_category)
  end
end
