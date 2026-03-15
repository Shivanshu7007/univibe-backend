class StudentIdVerification < ApplicationRecord
  STATUSES = %w[submitted reviewing manual_review verified rejected].freeze
  SOURCES = %w[camera gallery upload].freeze
  SIDES = %w[front back].freeze

  belongs_to :user
  has_one_attached :id_card_image

  validates :status, inclusion: { in: STATUSES }
  validates :id_card_source, inclusion: { in: SOURCES }
  validates :document_side, inclusion: { in: SIDES }
  validates :submitted_at, presence: true
  validates :fraud_score, inclusion: { in: 0..100 }
  validates :auto_flags_count, numericality: { greater_than_or_equal_to: 0 }

  scope :latest_first, -> { order(submitted_at: :desc, created_at: :desc) }

  def mark_review!(status:, notes:, metadata: {})
    update!(
      status:,
      review_notes: notes,
      review_metadata: review_metadata.merge(metadata),
      reviewed_at: Time.current,
      review_decision: status
    )
  end
end
