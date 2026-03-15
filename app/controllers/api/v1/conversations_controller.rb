module Api
  module V1
    class ConversationsController < BaseController
      def index
        conversations = Conversation
          .joins(:match)
          .includes(match: %i[user_a user_b], messages: :sender)
          .where(matches: { id: Match.for_user(current_user.id).active_only.select(:id) })
          .order(last_message_at: :desc)

        render json: conversations.map { |conversation| conversation_payload(conversation) }
      end

      def show
        conversation = scoped_conversations.find(params[:id])
        mark_messages_read!(conversation)

        render json: conversation_payload(conversation).merge(
          messages: conversation.messages.includes(:sender).order(:created_at).map { |message| message_payload(message) }
        )
      end

      def read
        conversation = scoped_conversations.find(params[:id])
        mark_messages_read!(conversation)

        render json: { success: true, conversation_id: conversation.id }
      end

      private

      def scoped_conversations
        Conversation.joins(:match).where(matches: { id: Match.for_user(current_user.id).active_only.select(:id) })
      end

      def mark_messages_read!(conversation)
        unread_messages = conversation.messages.where.not(sender_id: current_user.id).where(read_at: nil)
        return if unread_messages.empty?

        read_at = Time.current
        message_ids = unread_messages.pluck(:id)
        unread_messages.update_all(read_at:)

        ActionCable.server.broadcast(
          ConversationChannel.stream_name(conversation.id),
          {
            type: "message_read",
            conversation_id: conversation.id,
            message_ids:,
            read_at:
          }
        )
      end
    end
  end
end
