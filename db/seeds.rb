primary_config =
  ActiveRecord::Base.configurations.find_db_config("primary") ||
  ActiveRecord::Base.configurations.configs_for(env_name: Rails.env).first

ApplicationRecord.establish_connection(primary_config.configuration_hash)
ApplicationRecord.connection_pool.with_connection do
  %w[universities users campus_events].each do |table_name|
    unless ApplicationRecord.connection.data_source_exists?(table_name)
      raise "Missing table `#{table_name}` in #{Rails.env} seed run. Run `rails db:prepare` first."
    end
  end
end

[University, User, CampusEvent].each(&:reset_column_information)

admin_university = University.order(:created_at).first

unless admin_university
  admin_university = University.create!(
    name: "UniVibe Operations Campus",
    slug: "univibe-operations-campus",
    country_code: "IN",
    active: true,
    onboarding_enabled: false
  )
end

admin_user = User.find_or_initialize_by(email: "admin@univibe.com")
admin_user.assign_attributes(
  university: admin_university,
  full_name: "UniVibe Admin",
  role: "admin",
  verification_status: "verified",
  verified_at: Time.current,
  onboarding_completed: false,
  trust_score: 100,
  password: "password123",
  password_confirmation: "password123"
)
admin_user.save!

puts "Seeded admin user: admin@univibe.com / password123"
