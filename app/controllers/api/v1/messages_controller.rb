module Api
  module V1
    class MessagesController < BaseController
      def create
        conversation = Conversation.joins(:match).where(matches: { id: Match.for_user(current_user.id).select(:id) }).find(params[:conversation_id])
        message = conversation.messages.create!(sender: current_user, body: params.require(:body))
        recipient = conversation.participants.find { |user| user.id != current_user.id }
        ActionCable.server.broadcast(
          ConversationChannel.stream_name(conversation.id),
          {
            type: "message_created",
            conversation_id: conversation.id,
            last_message_at: message.created_at,
            message: message_payload(message)
          }
        )
        ExpoPushNotifier.notify_users(
          users: [recipient].compact,
          title: current_user.full_name.presence || current_user.email,
          body: message.body.truncate(120),
          data: {
            type: "message",
            conversation_id: conversation.id,
            sender_id: current_user.id
          }
        )

        render json: message_payload(message), status: :created
      end
    end
  end
end
