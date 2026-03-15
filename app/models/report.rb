class Report < ApplicationRecord
  STATUSES = %w[open reviewing resolved dismissed].freeze

  belongs_to :reporter, class_name: "User"
  belongs_to :reportable, polymorphic: true

  validates :reason, :status, presence: true
  validates :status, inclusion: { in: STATUSES }
end
