module Admin
  class DashboardController < BaseController
    def index
      @metrics = {
        universities: University.count,
        users: User.students_only.count,
        verified_users: User.students_only.verified.count,
        matches: Match.count,
        conversations: Conversation.count,
        messages: Message.count,
        campus_posts: CampusPost.count,
        campus_events: CampusEvent.count,
        reports: Report.count
      }

      @recent_users = User.students_only.includes(:university).order(created_at: :desc).limit(8)
      @recent_posts = CampusPost.includes(:user).order(published_at: :desc).limit(6)
      @recent_events = CampusEvent.includes(:creator, :university).order(starts_at: :asc).limit(6)
      @open_reports = Report.order(created_at: :desc).limit(6)
    end
  end
end
