module Api
  module V1
    class CampusEventsController < BaseController
      def index
        events = CampusEvent.includes(:creator, :university).where(university_id: current_user.university_id).order(:starts_at)
        render json: events.map { |event| campus_event_payload(event) }
      end

      def create
        render_error("Only admins can create campus events", status: :forbidden)
      end

      def rsvp
        event = CampusEvent.where(university_id: current_user.university_id).find(params[:id])
        attendance = EventAttendance.find_or_initialize_by(campus_event: event, user: current_user)
        attendance.status = params[:status].presence || "going"
        attendance.save!

        render json: {
          event: campus_event_payload(event.reload),
          attendance: {
            id: attendance.id,
            status: attendance.status
          }
        }
      end

      private

      def event_params
        params.permit(:title, :description, :category, :location, :starts_at, :ends_at)
      end
    end
  end
end
