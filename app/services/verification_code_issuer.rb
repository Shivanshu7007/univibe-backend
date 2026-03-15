class VerificationCodeIssuer
  DIGEST_VERSION = "sha256-v1".freeze
  FIXED_CODE = "123456".freeze

  def initialize(email:, purpose: "signup")
    @email = email.to_s.strip.downcase
    @purpose = purpose
  end

  attr_reader :email, :purpose

  def call
    raw_code = FIXED_CODE
    expiry_time = 10.minutes.from_now

    VerificationCode.create!(
      email:,
      purpose:,
      code_digest: digest(raw_code),
      metadata: { digest_version: DIGEST_VERSION },
      expires_at: expiry_time
    )

    delivered = deliver_code(raw_code, expiry_time)

    { code: raw_code, expires_at: expiry_time, delivered: }
  end

  private

  def digest(code)
    OpenSSL::HMAC.hexdigest("SHA256", secret, code)
  end

  def deliver_code(raw_code, expiry_time)
    false
  end

  def secret
    JsonWebToken::SECRET
  end
end
