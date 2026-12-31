class InquirySpamGuard
  MIN_AGE = 3.seconds
  MAX_AGE = 1.day
  MAX_URLS = 2
  TIMESTAMP_PURPOSE = "inquiry-timestamp"
  CHALLENGE_PURPOSE = "inquiry-challenge"

  Challenge = Struct.new(:left, :right, :token, keyword_init: true) do
    def question
      "What is #{left} + #{right}?"
    end

    def answer
      left + right
    end
  end

  def self.issue_timestamp(issued_at: Time.current)
    verifier.generate({ "issued_at" => issued_at.to_i }, purpose: TIMESTAMP_PURPOSE)
  end

  def self.timestamp_status(token)
    return :missing if token.blank?

    payload = verifier.verified(token, purpose: TIMESTAMP_PURPOSE)
    return :tampered if payload.blank?

    issued_at = payload["issued_at"] || payload[:issued_at]
    return :tampered if issued_at.blank?

    age = Time.current.to_i - issued_at.to_i
    return :too_fast if age < MIN_AGE
    return :expired if age > MAX_AGE

    :ok
  end

  def self.issue_challenge
    Challenge.new(left: rand(2..9), right: rand(2..9), token: nil).tap do |challenge|
      challenge.token = verifier.generate(
        { "answer" => challenge.answer, "issued_at" => Time.current.to_i },
        purpose: CHALLENGE_PURPOSE
      )
    end
  end

  def self.challenge_correct?(token, answer)
    return false if token.blank? || answer.blank?

    payload = verifier.verified(token, purpose: CHALLENGE_PURPOSE)
    return false if payload.blank?

    expected = payload["answer"] || payload[:answer]
    answer.to_s.strip == expected.to_s
  end

  def self.url_count(text)
    text.to_s.scan(%r{(?:https?://|www\.)[^\s]+}i).size
  end

  def self.too_many_urls?(text)
    url_count(text) > MAX_URLS
  end

  def self.verifier
    Rails.application.message_verifier("inquiry-spam")
  end
end
