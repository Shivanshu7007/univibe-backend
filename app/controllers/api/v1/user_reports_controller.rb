module Api
  module V1
    class UserReportsController < BaseController
      def create
        reported_user = current_user.university.users.find(params[:id])

        if reported_user.id == current_user.id
          return render_error("You cannot report yourself.")
        end

        report = Report.create!(
          reporter: current_user,
          reportable: reported_user,
          reason: params[:reason].presence || "Inappropriate behavior",
          notes: params[:notes],
          status: "open"
        )

        render json: { success: true, report_id: report.id }, status: :created
      end
    end
  end
end
