ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)

env_file = File.expand_path("../.env", __dir__)
if File.exist?(env_file)
  File.readlines(env_file, chomp: true).each do |line|
    next if line.strip.empty? || line.strip.start_with?("#")

    key, value = line.split("=", 2)
    next if key.to_s.strip.empty? || value.nil?

    cleaned = value.strip.gsub(/\A['"]|['"]\z/, "")
    ENV[key.strip] ||= cleaned
  end
end

require "bundler/setup" # Set up gems listed in the Gemfile.
require "bootsnap/setup" # Speed up boot time by caching expensive operations.
