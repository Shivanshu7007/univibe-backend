require "digest"

class StudentIdVerificationAssessor
  def initialize(user:, attributes:, image_sha256: nil, ocr_confidence: nil)
    @user = user
    @attributes = attributes.to_h.deep_stringify_keys
    @image_sha256 = image_sha256
    @ocr_confidence = ocr_confidence
  end

  attr_reader :user, :attributes, :image_sha256, :ocr_confidence

  def call
    fraud_signals = []

    extracted_name = pick("student_name", "name")
    college_name = pick("college_name", "institution_name")
    course_name = pick("course_name", "course")
    program_enrolled = pick("program_enrolled", "programme", "program")
    enrollment_number = pick("enrollment_number", "enrolment_no", "enrollment_no", "roll_no")

    if extracted_name.present? && user.full_name.present? && normalize(extracted_name) != normalize(user.full_name)
      fraud_signals << "name_mismatch"
    end

    if college_name.present? && user.university.name.present? && !normalize(college_name).include?(normalize(user.university.name))
      fraud_signals << "college_name_mismatch"
    end

    if course_name.blank?
      fraud_signals << "missing_course_name"
    end

    if program_enrolled.blank?
      fraud_signals << "missing_program_enrolled"
    end

    if enrollment_number.blank?
      fraud_signals << "missing_enrollment_number"
    elsif StudentIdVerification.where.not(user_id: user.id).exists?(enrollment_number:)
      fraud_signals << "duplicate_enrollment_number"
    end

    if image_sha256.present? && StudentIdVerification.where.not(user_id: user.id).exists?(image_sha256:)
      fraud_signals << "duplicate_id_image"
    end

    if ocr_confidence.present? && ocr_confidence.to_f < 45
      fraud_signals << "low_ocr_confidence"
    end

    if college_name.blank?
      fraud_signals << "missing_college_name"
    end

    {
      student_name: extracted_name,
      date_of_birth: pick("date_of_birth", "dob", "birth_date"),
      college_name: college_name,
      course_name: course_name,
      program_enrolled: program_enrolled,
      enrollment_number: enrollment_number,
      academic_year_label: pick("academic_year_label", "year"),
      campus_name: pick("campus_name"),
      extracted_fields: {
        student_name: extracted_name,
        date_of_birth: pick("date_of_birth", "dob", "birth_date"),
        college_name: college_name,
        course_name: course_name,
        program_enrolled: program_enrolled,
        enrollment_number: enrollment_number,
        academic_year_label: pick("academic_year_label", "year"),
        campus_name: pick("campus_name")
      }.compact,
      fraud_signals: fraud_signals,
      fraud_score: [fraud_signals.count * 20, 100].min,
      auto_flags_count: fraud_signals.count,
      manual_review_required: true,
      document_hash: enrollment_number.present? ? Digest::SHA256.hexdigest("#{user.university_id}:#{enrollment_number.downcase}") : nil
    }
  end

  private

  def pick(*keys)
    keys.lazy.map { |key| attributes[key].to_s.strip.presence }.find(&:present?)
  end

  def normalize(value)
    value.to_s.downcase.gsub(/[^a-z0-9]+/, " ").squeeze(" ").strip
  end
end
