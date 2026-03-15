class JsonWebToken
  SECRET = Rails.application.credentials.secret_key_base || ENV["SECRET_KEY_BASE"] || "dev-secret"

  def self.encode(payload, expires_at: 30.days.from_now)
    JWT.encode(payload.merge(exp: expires_at.to_i), SECRET, "HS256")
  end

  def self.decode(token)
    body = JWT.decode(token, SECRET, true, algorithm: "HS256").first
    body.with_indifferent_access
  rescue JWT::DecodeError
    nil
  end
end
