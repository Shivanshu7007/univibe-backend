require "csv"
require "json"
require "open3"
require "yaml"

namespace :universities do
  desc "Delete all imported universities and campus events"
  task reset_catalog: :environment do
    Report.delete_all
    Message.delete_all
    Conversation.delete_all
    Match.delete_all
    Swipe.delete_all
    EventAttendance.delete_all
    CampusPost.delete_all
    CampusEvent.delete_all
    VerificationCode.delete_all
    User.delete_all
    University.delete_all
    puts "Deleted all universities and dependent app data."
  end

  desc "Import Indian higher-education institutions from a CSV file"
  task :import_india_csv, [:file_path] => :environment do |_task, args|
    file_path = args[:file_path].to_s
    raise ArgumentError, "Usage: rails universities:import_india_csv[/absolute/path/to/file.csv]" if file_path.blank?
    raise ArgumentError, "CSV file not found: #{file_path}" unless File.exist?(file_path)

    rows = CSV.read(file_path, headers: true, encoding: "bom|utf-8")
    imported = 0
    skipped = 0

    rows.each_with_index do |row, index|
      attrs = row.to_h.transform_keys { |key| normalize_header(key) }
      name = first_present(attrs, %w[name institution_name college_name university_name institute_name])

      if name.blank?
        skipped += 1
        next
      end

      state_name = first_present(attrs, %w[state state_name state_ut])
      district_name = first_present(attrs, %w[district district_name])
      institution_type = first_present(attrs, %w[institution_type institute_type type category])
      email_domain = extract_domain(first_present(attrs, %w[email_domain domain email website web_site url]))
      country_code = first_present(attrs, %w[country_code country]) || "IN"

      slug_base = name.parameterize.presence || "campus-#{index + 1}"
      slug = unique_slug_for(slug_base, name:, state_name:, district_name:)

      university = University.find_or_initialize_by(slug:)
      university.assign_attributes(
        name: name.strip,
        country_code: normalize_country_code(country_code),
        state_name: presence_or_nil(state_name),
        district_name: presence_or_nil(district_name),
        institution_type: presence_or_nil(institution_type),
        email_domain: email_domain,
        active: true,
        onboarding_enabled: email_domain.present?
      )
      university.save!

      imported += 1
    end

    puts "Imported #{imported} institutions. Skipped #{skipped} rows without a usable institution name."
  end

  desc "Import Indian higher-education institutions from AISHE XLSX files"
  task :import_india_xlsx, [:file_path] => :environment do |_task, args|
    file_path = args[:file_path].to_s
    raise ArgumentError, "Usage: rails universities:import_india_xlsx[/absolute/path/to/file.xlsx]" if file_path.blank?
    raise ArgumentError, "XLSX file not found: #{file_path}" unless File.exist?(file_path)

    stdout, status = Open3.capture2("python3", Rails.root.join("script/import_aishe_xlsx.py").to_s, file_path)
    raise "Failed to parse XLSX file: #{file_path}" unless status.success?

    rows = JSON.parse(stdout)
    imported = 0

    rows.each do |row|
      imported += 1 if upsert_institution_row(row)
    end

    puts "Imported #{imported} institutions from #{File.basename(file_path)}."
  end

  desc "Import both AISHE college and university workbooks from Downloads"
  task import_india_downloads: :environment do
    files = [
      "/Users/shivanshumishra/Downloads/College-ALL COLLEGE.xlsx",
      "/Users/shivanshumishra/Downloads/University-ALL UNIVERSITIES.xlsx"
    ]

    files.each do |path|
      raise ArgumentError, "Missing file: #{path}" unless File.exist?(path)
      Rake::Task["universities:import_india_xlsx"].reenable
      Rake::Task["universities:import_india_xlsx"].invoke(path)
    end
  end

  desc "Mark only curated Tier 1 and Tier 2 campuses as priority-enabled"
  task apply_priority_filter: :environment do
    config = YAML.load_file(Rails.root.join("config/priority_campuses.yml"))
    tier_map = {}

    config.fetch("tier_1", []).each { |name| tier_map[normalize_name(name)] = "tier_1" }
    config.fetch("tier_2", []).each { |name| tier_map[normalize_name(name)] = "tier_2" }

    matched = 0

    University.find_each do |university|
      tier = tier_map[normalize_name(university.name)]
      next unless tier

      university.update_columns(priority_enabled: true, campus_tier: tier)
      matched += 1
    end

    puts "Marked #{matched} universities as priority campuses."
  end

  def upsert_institution_row(row)
    attrs = row.transform_keys { |key| normalize_header(key) }
    name = first_present(attrs, %w[name institution_name college_name university_name institute_name])
    return false if name.blank?

    aishe_code = first_present(attrs, %w[aishe_code])
    state_name = first_present(attrs, %w[state state_name state_ut])
    district_name = first_present(attrs, %w[district district_name])
    website = first_present(attrs, %w[website website_url web_site url])
    year = first_present(attrs, %w[year_of_establishment year])
    location_kind = first_present(attrs, %w[location location_type])
    institution_type = first_present(attrs, %w[college_type university_type institution_type institute_type type category])
    management_type = first_present(attrs, %w[manegement management management_type])
    parent_university_aishe_code = first_present(attrs, %w[university_aishe_code parent_university_aishe_code])
    parent_university_name = first_present(attrs, %w[university_name parent_university_name])
    country_code = "IN"
    source_kind = infer_source_kind(attrs)

    slug_base = name.parameterize.presence || "campus"
    slug = aishe_code.present? ? "#{source_kind}-#{aishe_code.parameterize}" : unique_slug_for(slug_base, name:, state_name:, district_name:)

    university = aishe_code.present? ? University.find_or_initialize_by(aishe_code:) : University.find_or_initialize_by(slug:)
    university.slug = slug
    university.name = name.to_s.strip
    university.country_code = country_code
    university.state_name = presence_or_nil(state_name)
    university.district_name = presence_or_nil(district_name)
    university.institution_type = presence_or_nil(institution_type)
    university.email_domain = nil if university.new_record?
    university.website_url = presence_or_nil(website)
    university.year_of_establishment = normalize_year(year)
    university.location_kind = presence_or_nil(location_kind)
    university.management_type = presence_or_nil(management_type)
    university.parent_university_aishe_code = presence_or_nil(parent_university_aishe_code)
    university.parent_university_name = presence_or_nil(parent_university_name)
    university.source_kind = source_kind
    university.active = true
    university.onboarding_enabled = false if university.new_record? || university.email_domain.blank?
    university.save!

    true
  end

  def normalize_header(value)
    value.to_s.strip.downcase.gsub(/[^a-z0-9]+/, "_").gsub(/\A_|_\z/, "")
  end

  def first_present(attrs, keys)
    keys.lazy.map { |key| attrs[key] }.find(&:present?)
  end

  def presence_or_nil(value)
    value.to_s.strip.presence
  end

  def normalize_country_code(value)
    return "IN" if value.to_s.strip.blank?

    normalized = value.to_s.strip.upcase
    normalized == "INDIA" ? "IN" : normalized
  end

  def normalize_year(value)
    raw = value.to_s.strip
    return nil if raw.blank? || raw == "-"

    year = raw.to_i
    year.positive? ? year : nil
  end

  def normalize_name(value)
    value.to_s.downcase.gsub(/[^a-z0-9]+/, " ").squeeze(" ").strip
  end

  def infer_source_kind(attrs)
    return "college" if attrs.key?("college_type") || attrs.key?("university_aishe_code")
    return "university" if attrs.key?("year_of_establishment") && !attrs.key?("college_type")

    "institution"
  end

  def unique_slug_for(base, name:, state_name:, district_name:)
    parts = [base, state_name, district_name].filter_map { |value| value.to_s.parameterize.presence }
    candidate = parts.join("-").presence || base
    existing = University.find_by(slug: candidate)
    return candidate if existing.blank? || existing.name == name.strip

    slug = candidate
    suffix = 2

    while University.exists?(slug:)
      slug = "#{candidate}-#{suffix}"
      suffix += 1
    end

    slug
  end
end
