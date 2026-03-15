class Conversation < ApplicationRecord
  belongs_to :match
  has_many :messages, dependent: :destroy

  delegate :user_a, :user_b, to: :match

  def participants
    [user_a, user_b]
  end
end
