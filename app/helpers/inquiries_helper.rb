module InquiriesHelper
  def inquiry_form_token
    @inquiry_form_token ||= InquirySpamGuard.issue_timestamp
  end

  def inquiry_challenge
    @inquiry_challenge ||= InquirySpamGuard.issue_challenge
  end

  def turnstile_enabled?
    TurnstileVerifier.enabled?
  end

  def social_profile_url(env_key)
    ENV[env_key].to_s.strip.presence
  end
end
