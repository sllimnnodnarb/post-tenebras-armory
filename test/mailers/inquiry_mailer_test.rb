require "test_helper"

class InquiryMailerTest < ActionMailer::TestCase
  test "new inquiry email includes customer details and admin link" do
    inquiry = Inquiry.create!(
      name: "Ada Lovelace",
      email: "ada@example.com",
      phone: "555-0100",
      message: "Looking for a .22 Creedmoor build.",
      product: products(:rifle),
      service: "Custom Rifle Builds"
    )

    email = InquiryMailer.new_inquiry(inquiry)

    assert_equal [Inquiry.recipient_email], email.to
    assert_equal ["ada@example.com"], email.reply_to
    assert_equal "New inquiry from Ada Lovelace", email.subject
    assert_match "Ada Lovelace", email.body.encoded
    assert_match "ada@example.com", email.body.encoded
    assert_match "555-0100", email.body.encoded
    assert_match "Looking for a .22 Creedmoor build.", email.body.encoded
    assert_match "Custom Rifle Builds", email.body.encoded
    assert_match products(:rifle).name, email.body.encoded
    assert_match Rails.application.routes.url_helpers.product_url(products(:rifle), host: "example.com"), email.body.encoded
    assert_match Rails.application.routes.url_helpers.admin_inquiry_url(inquiry, host: "example.com"), email.body.encoded
  end

  test "defaults the recipient when INQUIRY_EMAIL is unset" do
    original = ENV.delete("INQUIRY_EMAIL")
    inquiry = Inquiry.create!(name: "Ada", email: "ada@example.com", message: "Hello")

    email = InquiryMailer.new_inquiry(inquiry)

    assert_equal ["info@posttenebrasarmory.com"], email.to
  ensure
    ENV["INQUIRY_EMAIL"] = original if original
  end
end
