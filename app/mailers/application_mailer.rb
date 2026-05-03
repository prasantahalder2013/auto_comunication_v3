require 'net/http'

class ApplicationMailer < ActionMailer::Base
  default from: 'Metalmann <noreply@metalmanninternational.com>'
  layout 'mailer'

  private

  # Posts email content to the tracking API and returns a unique content_id.
  # The content_id is attached to SendGrid unique_args so webhook events can
  # be correlated back to the original email body via the tracking API.
  def register_email_content(content_body)
    content_id = SecureRandom.uuid

    uri     = URI.parse(ENV["EMAIL_CONTENT_TRACKER_URL"])
    http    = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true

    request = Net::HTTP::Post.new(uri.path)
    request["Content-Type"] = "application/json"
    request["X-API-Key"]    = ENV["EMAIL_CONTENT_TRACKER_API_KEY"]
    request.body            = { content_id: content_id, content_body: content_body }.to_json

    response = http.request(request)

    unless response.is_a?(Net::HTTPSuccess)
      Rails.logger.warn "EmailContentTracker: API returned #{response.code} for content_id #{content_id}"
    end

    content_id
  rescue StandardError => e
    Rails.logger.error "EmailContentTracker: Failed to register content — #{e.message}"
    nil
  end
end
