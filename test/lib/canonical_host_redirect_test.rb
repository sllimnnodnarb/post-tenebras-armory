require "test_helper"

class CanonicalHostRedirectTest < ActiveSupport::TestCase
  setup do
    @previous_host = ENV["CANONICAL_HOST"]
    ENV["CANONICAL_HOST"] = "posttenebrasarmory.com"
    @app = ->(_env) { [ 200, { "Content-Type" => "text/plain" }, [ "ok" ] ] }
    @middleware = CanonicalHostRedirect.new(@app)
  end

  teardown do
    if @previous_host
      ENV["CANONICAL_HOST"] = @previous_host
    else
      ENV.delete("CANONICAL_HOST")
    end
  end

  test "redirects www GET requests to the canonical https host" do
    status, headers, = call("GET", "www.posttenebrasarmory.com", "/products/1?ref=shop")

    assert_equal 301, status
    assert_equal "https://posttenebrasarmory.com/products/1?ref=shop", headers["Location"]
  end

  test "redirects the herokuapp host and preserves the query string" do
    status, headers, = call("GET", "post-tenebras-armory-1fe7f0492c1e.herokuapp.com", "/admin/products?status=active")

    assert_equal 301, status
    assert_equal "https://posttenebrasarmory.com/admin/products?status=active", headers["Location"]
  end

  test "uses 308 for non-GET requests so the method is preserved" do
    status, headers, = call("POST", "www.posttenebrasarmory.com", "/rails/active_storage/direct_uploads")

    assert_equal 308, status
    assert_equal "https://posttenebrasarmory.com/rails/active_storage/direct_uploads", headers["Location"]
  end

  test "does not redirect the canonical host" do
    status, _headers, body = call("GET", "posttenebrasarmory.com", "/")

    assert_equal 200, status
    assert_equal [ "ok" ], body
  end

  test "does not redirect when CANONICAL_HOST is unset" do
    ENV.delete("CANONICAL_HOST")

    status, _headers, body = call("GET", "www.posttenebrasarmory.com", "/")

    assert_equal 200, status
    assert_equal [ "ok" ], body
  end

  test "does not redirect ACM validation or health checks" do
    acme_status, = call("GET", "www.posttenebrasarmory.com", "/.well-known/acme-challenge/token")
    health_status, = call("GET", "post-tenebras-armory-1fe7f0492c1e.herokuapp.com", "/up")

    assert_equal 200, acme_status
    assert_equal 200, health_status
  end

  test "does not redirect direct upload requests on the canonical host" do
    status, _headers, body = call("POST", "posttenebrasarmory.com", "/rails/active_storage/direct_uploads")

    assert_equal 200, status
    assert_equal [ "ok" ], body
  end

  private

  def call(method, host, path)
    env = Rack::MockRequest.env_for("https://#{host}#{path}", method: method)
    @middleware.call(env)
  end
end
