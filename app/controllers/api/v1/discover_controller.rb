module Api
  module V1
    class DiscoverController < BaseController
      def index
        swiped_ids = current_user.sent_swipes.select(:target_id)
        matched_ids = Match
          .for_user(current_user.id)
          .active_only
          .pluck(:user_a_id, :user_b_id)
          .flatten
          .uniq

        users = User
          .includes(:university)
          .students_only
          .where(university_id: current_user.university_id)
          .where.not(id: swiped_ids)
          .where.not(id: matched_ids + [current_user.id])
          .where(onboarding_completed: true)
          .where(show_me_on_campus: true)
        users = users.where(degree_name: current_user.degree_name) if current_user.prefer_same_degree? && current_user.degree_name.present?
        users = users.where(academic_year: current_user.academic_year) if current_user.prefer_same_year? && current_user.academic_year.present?
        users = users.where(semester: current_user.semester) if current_user.prefer_same_semester? && current_user.semester.present?

        users = users
          .order(trust_score: :desc, last_active_at: :desc)
          .limit(25)

        render json: users.map { |user| user_payload(user) }
      end

      def create_swipe
        target = User
          .students_only
          .where(university_id: current_user.university_id, onboarding_completed: true)
          .find(params.require(:target_id))

        swipe = Swipe.create!(
          actor: current_user,
          target:,
          direction: params.require(:direction)
        )

        match = swipe.direction.in?(%w[like super_like]) ? Matchmaker.new(actor: current_user, target: swipe.target).call : nil
        if match
          broadcast_match_created(match)
        elsif swipe.direction.in?(%w[like super_like])
          broadcast_like_received(swipe)
        end

        render json: {
          swipe: {
            id: swipe.id,
            target_id: swipe.target_id,
            direction: swipe.direction
          },
          match: match ? match_payload(match) : nil
        }, status: :created
      end

      private

      def broadcast_match_created(match)
        [match.user_a, match.user_b].each do |viewer|
          ActionCable.server.broadcast(
            UserChannel.stream_name(viewer.id),
            {
              type: "match_created",
              match: match_payload(match, viewer:),
              conversation: conversation_payload(match.conversation, viewer:)
            }
          )
        end

        ExpoPushNotifier.notify_users(
          users: [match.user_a, match.user_b],
          title: "New match on UniVibe",
          body: "#{match.user_a.full_name.presence || "Someone"} and #{match.user_b.full_name.presence || "someone"} matched.",
          data: {
            type: "match",
            match_id: match.id,
            conversation_id: match.conversation&.id
          }
        )
      end

      def broadcast_like_received(swipe)
        ActionCable.server.broadcast(
          UserChannel.stream_name(swipe.target_id),
          {
            type: "like_received",
            pending_like: pending_like_payload(swipe)
          }
        )
      end
    end
  end
end
