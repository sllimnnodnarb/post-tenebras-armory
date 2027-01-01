require "test_helper"

class InquiriesControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @product = products(:rifle)
    InquiriesController.cache_store.clear
    @valid_params = inquiry_submission
  end

  test "creates an inquiry, emails the shop, and redirects to the form" do
    assert_difference("Inquiry.count", 1) do
      assert_enqueued_emails 1 do
        post inquiries_url, params: @valid_params
      end
    end

    inquiry = Inquiry.order(:id).last
    assert_equal "Ada Lovelace", inquiry.name
    assert_equal @product.id, inquiry.product_id
    assert_equal "Custom Rifle Builds", inquiry.service
    assert_equal "new", inquiry.status
    assert_redirected_to root_path(anchor: "custom-build")
    follow_redirect!
    assert_response :success
    assert_select "[role=status]", text: "Thanks! We'll be in touch soon."
  end

  test "re-renders the homepage with errors and keeps input" do
    assert_no_difference("Inquiry.count") do
      post inquiries_url, params: inquiry_submission(name: "", email: "bad", message: "")
    end

    assert_response :unprocessable_entity
    assert_select "#custom-build"
    assert_select "[role=alert]", text: /Please fix the following/
    assert_select "input[name='inquiry[email]'][value='bad']"
  end

  test "silently drops honeypot submissions" do
    assert_no_difference("Inquiry.count") do
      assert_no_enqueued_emails do
        post inquiries_url, params: inquiry_submission(website: "http://spam.example")
      end
    end

    assert_redirected_to root_path(anchor: "custom-build")
    follow_redirect!
    assert_select "[role=status]", text: "Thanks! We'll be in touch soon."
  end

  test "rejects submissions that are too fast, missing, tampered, or expired" do
    [
      InquirySpamGuard.issue_timestamp,
      nil,
      "tampered-token",
      InquirySpamGuard.issue_timestamp(issued_at: 2.days.ago)
    ].each do |token|
      assert_no_difference("Inquiry.count") do
        assert_no_enqueued_emails do
          params = inquiry_submission
          params[:inquiry][:form_token] = token
          post inquiries_url, params: params
        end
      end

      assert_response :unprocessable_entity
      assert_select "[role=alert]", text: /Please take a moment/
    end
  end

  test "rejects a wrong math answer, keeps input, and asks a new question" do
    params = inquiry_submission(challenge_answer: "0")
    original_token = params[:inquiry][:challenge_token]

    assert_no_difference("Inquiry.count") do
      assert_no_enqueued_emails do
        post inquiries_url, params: params
      end
    end

    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: /math question/
    assert_select "input[name='inquiry[name]'][value='Ada Lovelace']"
    assert_select "input[name='inquiry[email]'][value='ada@example.com']"
    new_token = css_select("input[name='inquiry[challenge_token]']").first["value"]
    assert_not_equal original_token, new_token
    assert_select "label[for=inquiry_challenge_answer]", text: /What is \d+ \+ \d+\?/
  end

  test "rejects messages with more than two urls" do
    assert_no_difference("Inquiry.count") do
      assert_no_enqueued_emails do
        post inquiries_url, params: inquiry_submission(
          message: "See https://a.example https://b.example https://c.example"
        )
      end
    end

    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: /at most 2 links/
    assert_select "textarea[name='inquiry[message]']", text: /https:\/\/a.example/
  end

  test "rate limits inquiry submissions" do
    5.times do |index|
      post inquiries_url, params: inquiry_submission(email: "ada#{index}@example.com")
      assert_redirected_to root_path(anchor: "custom-build")
    end

    assert_no_difference("Inquiry.count") do
      assert_no_enqueued_emails do
        post inquiries_url, params: inquiry_submission(email: "ada-limited@example.com")
      end
    end

    assert_redirected_to root_path(anchor: "custom-build")
    follow_redirect!
    assert_select "[role=alert]", text: /Too many inquiries/
  end

  test "skips turnstile when keys are unset" do
    get root_url
    assert_response :success
    assert_select ".cf-turnstile", count: 0
  end

  test "requires turnstile when keys are set" do
    with_turnstile_keys do
      get root_url
      assert_select ".cf-turnstile[data-sitekey='site-key']"

      assert_no_difference("Inquiry.count") do
        post inquiries_url, params: inquiry_submission
      end
      assert_response :unprocessable_entity
      assert_select "[role=alert]", text: /spam check/

      original_valid = TurnstileVerifier.method(:valid?)
      TurnstileVerifier.define_singleton_method(:valid?) { |*, **| true }
      begin
        assert_difference("Inquiry.count", 1) do
          post inquiries_url, params: inquiry_submission(email: "verified@example.com")
        end
      ensure
        TurnstileVerifier.define_singleton_method(:valid?, original_valid)
      end
      assert_redirected_to root_path(anchor: "custom-build")
    end
  end

  test "homepage prefills the form for a valid product" do
    get root_url(product_id: @product.id)
    assert_response :success
    assert_select "#custom-build"
    assert_select "p", text: "Inquiring about: #{@product.name}"
    assert_select "textarea[name='inquiry[message]']", text: "I'm interested in the #{@product.name}."
    assert_select "input[name='inquiry[product_id]'][value='#{@product.id}']"
    assert_select "input[name='inquiry[form_token]']"
    assert_select "input[name='inquiry[challenge_answer]']"
    assert_select "input[name='inquiry[challenge_answer]'][value]", count: 0
  end

  test "buy now buttons point at the custom build form" do
    get root_url
    assert_response :success
    assert_select "a", text: "Buy Now", minimum: 2
    assert_select "a[href='#{root_path(product_id: @product.id, anchor: "custom-build")}']", text: "Buy Now"
    assert_select "a[href='#{root_path(anchor: "custom-build")}']", text: "Buy Now"
  end

  private

  def inquiry_submission(overrides = {})
    challenge = InquirySpamGuard.issue_challenge
    inquiry = {
      name: "Ada Lovelace",
      email: "ada@example.com",
      phone: "555-0100",
      message: "I'm interested in a custom rifle.",
      product_id: @product.id,
      service: "Custom Rifle Builds",
      form_token: InquirySpamGuard.issue_timestamp(issued_at: 10.seconds.ago),
      challenge_token: challenge.token,
      challenge_answer: challenge.answer
    }.merge(overrides)

    { inquiry: inquiry }
  end

  def with_turnstile_keys
    original_site = ENV["TURNSTILE_SITE_KEY"]
    original_secret = ENV["TURNSTILE_SECRET_KEY"]
    ENV["TURNSTILE_SITE_KEY"] = "site-key"
    ENV["TURNSTILE_SECRET_KEY"] = "secret-key"
    yield
  ensure
    ENV["TURNSTILE_SITE_KEY"] = original_site
    ENV["TURNSTILE_SECRET_KEY"] = original_secret
  end
end
