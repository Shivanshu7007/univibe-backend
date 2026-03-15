class University < ApplicationRecord
  PRIORITY_TIERS = %w[tier_1 tier_2 tier_3].freeze

  has_many :users, dependent: :restrict_with_exception
  has_many :campus_events, dependent: :restrict_with_exception

  scope :priority_campuses, -> { where(priority_enabled: true) }
  scope :active_for_onboarding, -> { priority_campuses.where(active: true, onboarding_enabled: true).where.not(email_domain: [nil, ""]) }
  scope :available_for_admin_events, -> { where(active: true).order(:name) }
  scope :available_for_signup_picker, -> { order(:name) }

  validates :name, :slug, :country_code, presence: true
  validates :slug, uniqueness: true
  validates :email_domain, uniqueness: true, allow_blank: true
  validates :aishe_code, uniqueness: true, allow_blank: true
  validates :campus_tier, inclusion: { in: PRIORITY_TIERS }, allow_blank: true
end
