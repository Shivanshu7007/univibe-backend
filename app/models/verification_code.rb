class VerificationCode < ApplicationRecord
  PURPOSES = %w[signup login email_change].freeze

  validates :email, :code_digest, :expires_at, presence: true
  validates :purpose, inclusion: { in: PURPOSES }

  scope :active, -> { where(consumed_at: nil).where("expires_at > ?", Time.current) }

  def consume!
    update!(consumed_at: Time.current)
  end
end
