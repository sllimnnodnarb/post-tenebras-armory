require "net/http"
require "json"

class TurnstileVerifier
  VERIFY_URL = URI("https://challenges.cloudflare.com/turnstile/v0/siteverify")

  def self.enabled?
    ENV["TURNSTILE_SITE_KEY"].present? && ENV["TURNSTILE_SECRET_KEY"].present?
  end

  def self.valid?(token, remote_ip: nil)
    return false if token.blank?

    response = Net::HTTP.post_form(
      VERIFY_URL,
      {
        "secret" => ENV["TURNSTILE_SECRET_KEY"],
        "response" => token,
        "remoteip" => remote_ip
      }.compact
    )
    JSON.parse(response.body)["success"] == true
  rescue StandardError => error
    Rails.logger.error("[Turnstile] Verification failed: #{error.class}: #{error.message}")
    false
  end
end
