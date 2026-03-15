require "json"
require "digest"

class CampusCatalog
  Entry = Struct.new(:name, :state_name, :district_name, :institution_type, :slug, keyword_init: true)

  class << self
    def all
      @all ||= load_entries
    end

    def search(query:, limit: 20)
      scope = all
      trimmed = query.to_s.strip.downcase

      if trimmed.present?
        scope = scope.select do |entry|
          [
            entry.name,
            entry.state_name,
            entry.district_name,
            entry.institution_type
          ].compact.any? { |value| value.downcase.include?(trimmed) }
        end
      end

      scope.first(limit)
    end

    private

    def load_entries
      rows = []
      rows.concat(parse_file(Rails.root.join("..", "universities.json"), "University"))
      rows.concat(parse_file(Rails.root.join("..", "colleges.json"), "College"))

      rows
        .uniq { |entry| [entry.name.downcase, entry.state_name.to_s.downcase, entry.district_name.to_s.downcase] }
        .sort_by { |entry| entry.name.upcase }
    end

    def parse_file(path, institution_type)
      return [] unless File.exist?(path)

      JSON.parse(File.read(path)).filter_map do |row|
        name = row["Name"].to_s.strip
        next if name.blank?

        state_name = row["State"].to_s.strip.presence
        district_name = row["District"].to_s.strip.presence
        slug_seed = [name, state_name, district_name, institution_type].compact.join("-")

        Entry.new(
          name:,
          state_name: state_name,
          district_name: district_name,
          institution_type: institution_type,
          slug: "#{name.parameterize}-#{Digest::MD5.hexdigest(slug_seed)[0, 8]}"
        )
      end
    end
  end
end
