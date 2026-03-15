module Admin
  class CollegesController < BaseController
    before_action :require_full_admin!

    COLLEGES_PER_PAGE = 24
    STUDENTS_PER_PAGE = 20

    def index
      @query = params[:q].to_s.strip
      scoped_colleges = filtered_college_scope
      scoped_colleges = scoped_colleges.order("students_count DESC", "universities.name ASC")

      @colleges_page = current_page_param(:page)
      @colleges_total = filtered_college_base_scope.distinct.count(:id)
      @colleges_total_pages = total_pages(@colleges_total, COLLEGES_PER_PAGE)
      @colleges = scoped_colleges.offset((@colleges_page - 1) * COLLEGES_PER_PAGE).limit(COLLEGES_PER_PAGE)
    end

    def show
      @college = University.find(params[:id])
      scoped_students = @college.users.students_only.where(onboarding_completed: true).order(last_active_at: :desc, created_at: :desc)
      @student_count = scoped_students.count
      @active_count = scoped_students.where("last_active_at >= ?", 30.days.ago).count
      @verified_count = scoped_students.verified.count
      @event_count = @college.campus_events.count
      @students_page = current_page_param(:students_page)
      @students_total_pages = total_pages(@student_count, STUDENTS_PER_PAGE)
      @students = scoped_students.offset((@students_page - 1) * STUDENTS_PER_PAGE).limit(STUDENTS_PER_PAGE)
    end

    private

    def filtered_college_scope
      college_scope.merge(filtered_college_base_scope)
    end

    def filtered_college_base_scope
      scope = University.left_joins(:users).where("users.role = ? OR users.id IS NULL", User.roles[:student])
      scope = scope.where("universities.name ILIKE :q OR universities.state_name ILIKE :q OR universities.district_name ILIKE :q", q: "%#{@query}%") if @query.present?
      scope
    end

    def college_scope
      University
        .left_joins(:users)
        .where("users.role = ? OR users.id IS NULL", User.roles[:student])
        .select(<<~SQL.squish)
          universities.*,
          COUNT(users.id) AS students_count,
          COUNT(*) FILTER (WHERE users.onboarding_completed = TRUE) AS lobby_users_count,
          COUNT(*) FILTER (WHERE users.verification_status = 'verified') AS verified_users_count
        SQL
        .group("universities.id")
    end

    def current_page_param(key)
      [params[key].to_i, 1].max
    end

    def total_pages(total_count, per_page)
      [(total_count.to_f / per_page).ceil, 1].max
    end
  end
end
