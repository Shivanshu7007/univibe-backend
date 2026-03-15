require "net/http"
require "uri"
require "json"

class ExpoPushNotifier
  PUSH_ENDPOINT = URI("https://exp.host/--/api/v2/push/send")

  def self.notify_users(users:, title:, body:, data: {})
    tokens = users.flat_map(&:expo_push_tokens).compact.uniq.select { |token| token.to_s.start_with?("ExponentPushToken[") }
    return if tokens.empty?

    payload = tokens.map do |token|
      {
        to: token,
        title:,
        body:,
        sound: "default",
        priority: "high",
        channelId: "default",
        data:
      }
    end

    request = Net::HTTP::Post.new(PUSH_ENDPOINT)
    request["Content-Type"] = "application/json"
    request.body = JSON.generate(payload)

    Net::HTTP.start(PUSH_ENDPOINT.host, PUSH_ENDPOINT.port, use_ssl: true) do |http|
      http.request(request)
    end
  rescue StandardError => error
    Rails.logger.warn("Expo push failed: #{error.class}: #{error.message}")
  end
end
