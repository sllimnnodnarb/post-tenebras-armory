# Redirect alternate production hosts to the canonical domain.
# Set CANONICAL_HOST to enable this. Leave it unset to turn the redirect off.
class CanonicalHostRedirect
  REDIRECT_HOSTS = %w[
    www.posttenebrasarmory.com
    post-tenebras-armory-1fe7f0492c1e.herokuapp.com
  ].freeze

  def initialize(app)
    @app = app
  end

  def call(env)
    request = Rack::Request.new(env)
    canonical_host = ENV["CANONICAL_HOST"].to_s.strip.downcase

    return @app.call(env) if canonical_host.empty?
    return @app.call(env) if skip_redirect?(request)
    return @app.call(env) unless redirect_host?(request.host)
    return @app.call(env) if request.host.to_s.downcase == canonical_host

    location = "https://#{canonical_host}#{request.fullpath}"
    status = request.get? || request.head? ? 301 : 308
    [ status, { "Location" => location, "Content-Type" => "text/plain", "Content-Length" => "0" }, [] ]
  end

  private

  def redirect_host?(host)
    REDIRECT_HOSTS.include?(host.to_s.downcase)
  end

  def skip_redirect?(request)
    path = request.path.to_s
    path == "/up" || path.start_with?("/.well-known/")
  end
end
