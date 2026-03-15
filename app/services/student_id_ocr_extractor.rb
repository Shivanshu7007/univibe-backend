require "open3"
require "digest"

class StudentIdOcrExtractor
  PROGRAM_PATTERNS = [
    /b\.?\s*tech/i,
    /m\.?\s*tech/i,
    /bca/i,
    /mca/i,
    /bba/i,
    /mba/i,
    /b\.?\s*sc/i,
    /m\.?\s*sc/i,
    /b\.?\s*a/i,
    /m\.?\s*a/i,
    /b\.?\s*com/i,
    /m\.?\s*com/i,
    /ph\.?\s*d/i,
    /pgdm/i,
    /llb/i,
    /ba llb/i,
    /bds/i,
    /mbbs/i
  ].freeze

  COURSE_HINTS = /(computer|science|engineering|technology|management|commerce|arts|law|business|design|media|pharmacy|biotech|economics)/i

  def initialize(uploaded_file:, expected_university_name:)
    @uploaded_file = uploaded_file
    @expected_university_name = expected_university_name.to_s
  end

  def call
    text = extract_text
    lines = normalize_lines(text)
    fields = parse_fields(lines)

    {
      fields:,
      confidence: confidence_for(fields, text),
      metadata: {
        provider: ocr_provider,
        raw_text: text.first(4_000),
        raw_text_sha256: Digest::SHA256.hexdigest(text),
        extracted_at: Time.current.iso8601
      },
      image_sha256: Digest::SHA256.file(uploaded_file.tempfile.path).hexdigest
    }
  end

  private

  attr_reader :uploaded_file, :expected_university_name

  def extract_text
    return "" unless uploaded_file.respond_to?(:tempfile) && File.exist?(uploaded_file.tempfile.path)

    if tesseract_available?
      output, status = Open3.capture2e("tesseract", uploaded_file.tempfile.path, "stdout", "--psm", "6")
      return output.to_s if status.success?
    end

    ""
  rescue StandardError
    ""
  end

  def tesseract_available?
    @tesseract_available ||= system("which", "tesseract", out: File::NULL, err: File::NULL)
  end

  def ocr_provider
    tesseract_available? ? "tesseract" : "unavailable"
  end

  def normalize_lines(text)
    text.to_s
      .split(/\r?\n/)
      .map { |line| line.gsub(/[[:space:]]+/, " ").strip }
      .reject(&:blank?)
  end

  def parse_fields(lines)
    {
      student_name: extract_student_name(lines),
      date_of_birth: extract_date_of_birth(lines),
      college_name: extract_college_name(lines),
      course_name: extract_course_name(lines),
      program_enrolled: extract_program(lines),
      enrollment_number: extract_enrollment_number(lines),
      academic_year_label: extract_academic_year(lines),
      campus_name: extract_campus_name(lines)
    }.compact
  end

  def extract_student_name(lines)
    labelled_value(lines, /name of student|student name|name/i) ||
      lines.find do |line|
        next false if line.length < 6 || line.length > 48
        next false if line.match?(/university|college|institute|enrol|program|course|department|campus|valid|issue/i)

        alpha_ratio = line.gsub(/[^A-Za-z]/, "").length.to_f / [line.length, 1].max
        alpha_ratio > 0.55 && line.match?(/\A[A-Z][A-Za-z .'-]+\z/)
      end
  end

  def extract_date_of_birth(lines)
    labelled_value(lines, /dob|date of birth|birth date/i) ||
      lines.lazy.map do |line|
        match = line.match(/\b(\d{1,2}[\/-]\d{1,2}[\/-]\d{2,4})\b/)
        match && match[1]
      end.find(&:present?)
  end

  def extract_college_name(lines)
    labelled_value(lines, /college|university|institute|institution/i) ||
      lines.find { |line| line.match?(/university|college|institute|school of/i) } ||
      expected_university_name.presence
  end

  def extract_course_name(lines)
    labelled_value(lines, /course|branch|department|stream/i) ||
      lines.find { |line| line.match?(COURSE_HINTS) }
  end

  def extract_program(lines)
    labelled_value(lines, /programme|program/i) ||
      lines.find { |line| PROGRAM_PATTERNS.any? { |pattern| line.match?(pattern) } }
  end

  def extract_enrollment_number(lines)
    labelled_value(lines, /enrol(?:l)?ment|enrollment|roll no|roll number|registration|student id/i) ||
      lines.lazy.map do |line|
        match = line.match(/\b[A-Z0-9][A-Z0-9\/-]{5,}\b/i)
        match && match[0]
      end.find(&:present?)
  end

  def extract_academic_year(lines)
    labelled_value(lines, /year|semester|session|batch/i) ||
      lines.find { |line| line.match?(/\b([1-6](?:st|nd|rd|th)? year|semester\s*[1-8]|20\d{2}\s*-\s*20\d{2})\b/i) }
  end

  def extract_campus_name(lines)
    labelled_value(lines, /campus/i) ||
      lines.find { |line| line.match?(/campus/i) }
  end

  def labelled_value(lines, label_pattern)
    lines.each do |line|
      match = line.match(/#{label_pattern}\s*[:\-]?\s*(.+)\z/i)
      return match[1].strip if match && match[1].present?
    end

    nil
  end

  def confidence_for(fields, text)
    return 0.0 if text.blank?

    score = 15.0
    score += 15.0 if fields[:student_name].present?
    score += 20.0 if fields[:college_name].present?
    score += 20.0 if fields[:enrollment_number].present?
    score += 15.0 if fields[:program_enrolled].present? || fields[:course_name].present?
    score += 15.0 if fields[:academic_year_label].present?
    [score, 98.0].min.round(2)
  end
end
