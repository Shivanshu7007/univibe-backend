module Api
  module V1
    class MatchesController < BaseController
      def likes_received
        render json: pending_incoming_likes.map { |swipe| pending_like_payload(swipe) }
      end

      def index
        matches = Match
          .for_user(current_user.id)
          .active_only
          .includes(:conversation, :user_a, :user_b)
          .order(matched_at: :desc)
        render json: matches.map { |match| match_payload(match) }
      end

      def unmatch
        match = Match.for_user(current_user.id).find(params[:id])
        conversation_id = match.conversation&.id

        match.update!(status: :unmatched)
        match.conversation&.destroy
        broadcast_match_removed(match, conversation_id)

        render json: { success: true, match_id: match.id }
      end

      private

      def pending_incoming_likes
        matched_user_ids = Match
          .for_user(current_user.id)
          .active_only
          .pluck(:user_a_id, :user_b_id)
          .flatten
          .uniq - [current_user.id]

        current_user.received_swipes
          .includes(actor: [:university, { profile_image_attachment: :blob }])
          .where(direction: %w[like super_like])
          .where.not(actor_id: current_user.sent_swipes.select(:target_id))
          .where.not(actor_id: matched_user_ids)
          .order(created_at: :desc)
      end

      def broadcast_match_removed(match, conversation_id)
        [match.user_a_id, match.user_b_id].each do |user_id|
          ActionCable.server.broadcast(
            UserChannel.stream_name(user_id),
            {
              type: "match_removed",
              match_id: match.id,
              conversation_id:
            }
          )
        end
      end
    end
  end
end
