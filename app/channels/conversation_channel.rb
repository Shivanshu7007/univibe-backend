class ConversationChannel < ApplicationCable::Channel
  def subscribed
    conversation = Conversation
      .joins(:match)
      .where(matches: { id: Match.for_user(current_user.id).active_only.select(:id) })
      .find_by(id: params[:conversation_id])

    reject unless conversation

    stream_from self.class.stream_name(conversation.id)
  end

  def self.stream_name(conversation_id)
    "conversation:#{conversation_id}"
  end
end
