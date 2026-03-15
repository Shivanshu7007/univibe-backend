class Message < ApplicationRecord
  belongs_to :conversation
  belongs_to :sender, class_name: "User"

  validates :body, presence: true

  after_commit :touch_conversation_timestamp, on: :create

  private

  def touch_conversation_timestamp
    conversation.update_column(:last_message_at, created_at)
  end
end
