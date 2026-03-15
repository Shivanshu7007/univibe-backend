module Admin
  class CampusEventsController < BaseController
    before_action :require_event_admin!

    def index
      @events = CampusEvent.includes(:creator, :university).order(starts_at: :asc)
    end

    def new
      @event = CampusEvent.new
      @selected_university = University.find_by(id: @event.university_id)
      @category_options = CampusEvent.category_options
    end

    def create
      @event = CampusEvent.new(event_params)
      @event.creator = current_admin_user
      @selected_university = University.find_by(id: @event.university_id)
      @category_options = CampusEvent.category_options

      if @event.save
        redirect_to admin_campus_events_path, notice: "Campus event created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def college_search
      query = params[:q].to_s.strip
      universities = University.available_for_admin_events
      universities =
        if query.present?
          universities.where(
            "name ILIKE :query OR state_name ILIKE :query OR district_name ILIKE :query OR aishe_code ILIKE :query",
            query: "%#{query}%"
          )
        else
          universities.none
        end

      render json: universities.limit(25).map { |university|
        {
          id: university.id,
          name: university.name,
          state_name: university.state_name,
          district_name: university.district_name,
          institution_type: university.institution_type,
          aishe_code: university.aishe_code
        }
      }
    end

    private

    def event_params
      params.require(:campus_event).permit(:title, :description, :category, :sub_category, :location, :starts_at, :ends_at, :university_id)
    end
  end
end
