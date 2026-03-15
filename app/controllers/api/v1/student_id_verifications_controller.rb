module Api
  module V1
    class StudentIdVerificationsController < BaseController
      def show
        verification = current_user.latest_student_id_verification
        return render json: { verification: nil } unless verification

        render json: { verification: student_id_verification_payload(verification) }
      end

      def preview
        uploaded_image = params[:id_card_image]
        return render_error("Student ID image is required") unless uploaded_image.present?

        preview = StudentIdOcrExtractor.new(
          uploaded_file: uploaded_image,
          expected_university_name: current_user.university.name
        ).call

        render json: { preview: student_id_preview_payload(preview) }
      end

      def create
        uploaded_image = params[:id_card_image]
        return render_error("Student ID image is required") unless uploaded_image.present?

        verification = current_user.student_id_verifications.build(
          id_card_source: params[:id_card_source].presence || "upload",
          document_side: params[:document_side].presence || "front",
          submitted_at: Time.current,
          ocr_confidence: params[:ocr_confidence]
        )

        ocr_result = StudentIdOcrExtractor.new(
          uploaded_file: uploaded_image,
          expected_university_name: current_user.university.name
        ).call

        verification.id_card_image.attach(uploaded_image)

        merged_attributes = ocr_result[:fields].merge(verification_params.to_h.compact_blank)
        assessed = StudentIdVerificationAssessor.new(
          user: current_user,
          attributes: merged_attributes,
          image_sha256: ocr_result[:image_sha256],
          ocr_confidence: ocr_result[:confidence]
        ).call
        verification.assign_attributes(assessed)
        verification.status = verification.manual_review_required ? "manual_review" : "reviewing"
        verification.ocr_confidence = ocr_result[:confidence]
        verification.image_sha256 = ocr_result[:image_sha256]
        verification.extracted_fields = verification.extracted_fields.merge(ocr_result[:metadata])
        verification.save!

        render json: { verification: student_id_verification_payload(verification) }, status: :created
      end

      private

      def verification_params
        params.permit(
          :student_name,
          :date_of_birth,
          :college_name,
          :course_name,
          :program_enrolled,
          :enrollment_number,
          :academic_year_label,
          :campus_name
        )
      end
    end
  end
end
