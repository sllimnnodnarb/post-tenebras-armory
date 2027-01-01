require "test_helper"

class InquirySpamGuardTest < ActiveSupport::TestCase
  test "accepts a timestamp that is old enough and newer than a day" do
    token = InquirySpamGuard.issue_timestamp(issued_at: 10.seconds.ago)
    assert_equal :ok, InquirySpamGuard.timestamp_status(token)
  end

  test "rejects missing, tampered, too-fast, and expired timestamps" do
    assert_equal :missing, InquirySpamGuard.timestamp_status(nil)
    assert_equal :tampered, InquirySpamGuard.timestamp_status("not-a-token")
    assert_equal :too_fast, InquirySpamGuard.timestamp_status(InquirySpamGuard.issue_timestamp)
    assert_equal :expired, InquirySpamGuard.timestamp_status(InquirySpamGuard.issue_timestamp(issued_at: 2.days.ago))
  end

  test "verifies the math challenge from the signed token" do
    challenge = InquirySpamGuard.issue_challenge
    assert_match(/\AWhat is \d+ \+ \d+\?\z/, challenge.question)
    assert InquirySpamGuard.challenge_correct?(challenge.token, challenge.answer)
    assert_not InquirySpamGuard.challenge_correct?(challenge.token, challenge.answer + 1)
    assert_not InquirySpamGuard.challenge_correct?("tampered", challenge.answer)
  end

  test "counts urls and rejects more than two" do
    assert_equal 2, InquirySpamGuard.url_count("See https://example.com and www.example.org")
    assert_not InquirySpamGuard.too_many_urls?("https://a.test https://b.test")
    assert InquirySpamGuard.too_many_urls?("https://a.test https://b.test https://c.test")
  end
end
