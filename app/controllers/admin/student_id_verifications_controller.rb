module Admin
  class StudentIdVerificationsController < BaseController
    before_action :require_full_admin!

    def index
      @verifications = StudentIdVerification.includes(:user).latest_first.limit(200)
    end

    def show
      @verification = verification_scope.find(params[:id])
    end

    def update
      @verification = verification_scope.find(params[:id])
      next_status = params.require(:student_id_verification).fetch(:status)
      notes = params[:student_id_verification][:review_notes].to_s

      @verification.mark_review!(status: next_status, notes:, metadata: { reviewed_by: current_admin_user&.email })

      if next_status == "verified"
        @verification.user.update!(verification_status: "verified", verified_at: Time.current)
      elsif next_status == "rejected"
        @verification.user.update!(verification_status: "rejected")
      end

      redirect_to admin_student_id_verification_path(@verification), notice: "Verification review updated."
    end

    private

    def verification_scope
      StudentIdVerification.includes(id_card_image_attachment: :blob, user: :university)
    end
  end
end
