module Api
  module V1
    class AuthController < BaseController
      skip_before_action :authenticate_user!, only: %i[send_verification_code verify_code preview_student_id register login reactivate]

      def send_verification_code
        email = params.require(:email).to_s.strip.downcase
        return render_error("Use a valid academic email address") unless academic_email?(email)

        result = VerificationCodeIssuer.new(email:).call

        render json: {
          message: "Verification code sent",
          expires_at: result[:expires_at],
          preview_code: result[:delivered] ? nil : result[:code]
        }
      end

      def verify_code
        email = params.require(:email).to_s.strip.downcase
        code = params.require(:code).to_s
        verification = VerificationCode.active.where(email:, purpose: "signup").order(created_at: :desc).first

        return render_error("Verification code not found or expired") unless verification
        return render_error("Incorrect verification code") unless valid_verification_code?(verification, code)

        verification.consume!

        existing_user = User.find_by(email:)
        if existing_user
          if existing_user.deactivated?
            return render json: {
              verified: true,
              existing_user: true,
              deactivated_user: true,
              reactivation_token: JsonWebToken.encode({ user_id: existing_user.id, purpose: "reactivate_account" }, expires_at: 20.minutes.from_now)
            }
          end

          existing_user.update_column(:last_active_at, Time.current)
          return render json: {
            verified: true,
            existing_user: true,
            token: JsonWebToken.encode({ user_id: existing_user.id }),
            user: user_payload(existing_user)
          }
        end

        render json: {
          verified: true,
          existing_user: false,
          signup_token: JsonWebToken.encode({ email:, purpose: "signup_verified" }, expires_at: 20.minutes.from_now)
        }
      end

      def register
        payload = JsonWebToken.decode(params.require(:signup_token).to_s)
        return render_error("Invalid signup token", status: :unauthorized) unless payload&.dig(:purpose) == "signup_verified"

        university = resolve_university_for_signup!(
          params[:university_slug],
          payload[:email],
          params[:university_name],
          params[:university_state],
          params[:university_district],
          params[:institution_type]
        )
        return render_error("Email domain does not match selected college") unless academic_email_matches_university?(payload[:email], university)

        generated_password = SecureRandom.hex(16)
        user = User.find_or_initialize_by(email: payload[:email])
        user.assign_attributes(
          university:,
          full_name: params[:full_name],
          age: params[:age],
          major: params[:major],
          academic_year: params[:academic_year],
          semester: params[:semester],
          bio: params[:bio],
          avatar_url: params[:avatar_url],
          photo_urls: Array(params[:photo_urls]),
          interests: Array(params[:interests]),
          onboarding_completed: params[:onboarding_completed] || false,
          trust_score: params[:trust_score] || user.trust_score || 80,
          last_active_at: Time.current
        )

        if user.password_digest.blank?
          password = params[:password].presence || generated_password
          user.password = password
          user.password_confirmation = params[:password_confirmation].presence || password
        end

        user.verification_status = "verified"
        user.verified_at = Time.current
        user.save!

        render_auth_payload(user)
      end

      def reactivate
        payload = JsonWebToken.decode(params.require(:reactivation_token).to_s)
        return render_error("Invalid reactivation token", status: :unauthorized) unless payload&.dig(:purpose) == "reactivate_account"

        user = User.find_by(id: payload[:user_id])
        return render_error("Account not found", status: :not_found) unless user

        user.update!(account_status: :active, last_active_at: Time.current)
        render_auth_payload(user)
      end

      def preview_student_id
        payload = JsonWebToken.decode(params.require(:signup_token).to_s)
        return render_error("Invalid signup token", status: :unauthorized) unless payload&.dig(:purpose) == "signup_verified"
        return render_error("Student ID image is required") unless params[:id_card_image].present?

        expected_university_name = if params[:university_slug].present?
          University.find_by(slug: params[:university_slug].to_s)&.name.to_s
        end

        preview = StudentIdOcrExtractor.new(
          uploaded_file: params[:id_card_image],
          expected_university_name: expected_university_name.presence || payload[:email].to_s.split("@").last.to_s
        ).call

        render json: { preview: student_id_preview_payload(preview) }
      end

      def login
        user = User.find_by!(email: params.require(:email).to_s.strip.downcase)
        return render_error("Invalid email or password", status: :unauthorized) unless user.authenticate(params.require(:password).to_s)

        user.update_column(:last_active_at, Time.current)
        render_auth_payload(user)
      end

      private

      def academic_email?(email)
        domain = email.split("@").last
        domain.present? && (domain.ends_with?(".edu") || domain.ends_with?(".edu.in") || domain.ends_with?(".ac.in"))
      end

      def academic_email_matches_university?(email, university)
        email_domain = email.to_s.split("@").last.to_s.downcase
        university_domain = university.email_domain.to_s.downcase

        return false if email_domain.blank?
        return true if university_domain.blank?

        email_domain == university_domain
      end

      def resolve_university_for_signup!(university_slug, email, university_name = nil, university_state = nil, university_district = nil, institution_type = nil)
        domain = email.to_s.split("@").last.to_s.downcase
        if university_slug.present?
          selected_university = University.find_by(slug: university_slug) || University.find_by(name: university_name.to_s.strip)
          selected_university ||= University.create!(
            slug: university_slug,
            name: university_name.presence || university_slug.to_s.tr("-", " ").titleize,
            email_domain: domain.presence,
            country_code: domain.end_with?(".in") ? "IN" : "US",
            active: true,
            onboarding_enabled: true,
            state_name: university_state.presence,
            district_name: university_district.presence,
            institution_type: institution_type.presence
          )
          if selected_university.email_domain.blank? && domain.present?
            selected_university.update_columns(email_domain: domain, onboarding_enabled: true)
          end
          return selected_university
        end

        exact_match = University.find_by(email_domain: domain)
        return exact_match if exact_match

        keyword = domain.split(".").first.to_s.gsub(/[^a-z0-9]+/, " ").strip
        guessed_match = if keyword.present?
          University.where("LOWER(name) LIKE ?", "%#{keyword.downcase}%").order(:name).first
        end

        if guessed_match
          guessed_match.update_columns(email_domain: domain, onboarding_enabled: true) if guessed_match.email_domain.blank?
          return guessed_match
        end

        University.create!(
          slug: domain.parameterize,
          name: "#{keyword.titleize} University".strip,
          email_domain: domain,
          country_code: domain.end_with?(".in") ? "IN" : "US",
          active: true,
          onboarding_enabled: true
        )
      end

      def valid_verification_code?(verification, code)
        digest_version = verification.metadata.to_h["digest_version"]

        if digest_version == VerificationCodeIssuer::DIGEST_VERSION
          expected = OpenSSL::HMAC.hexdigest("SHA256", JsonWebToken::SECRET, code)
          ActiveSupport::SecurityUtils.secure_compare(verification.code_digest, expected)
        else
          BCrypt::Password.new(verification.code_digest).is_password?(code)
        end
      end
    end
  end
end
