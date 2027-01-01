class InquiriesController < ApplicationController
  rate_limit to: 5, within: 10.minutes, only: :create, with: -> { inquiry_rate_limited }

  def create
    @inquiry = Inquiry.new(inquiry_params)
    @inquiry.product_id = nil unless Product.exists?(id: @inquiry.product_id)

    if @inquiry.honeypot_filled?
      log_spam("honeypot")
      redirect_to root_path(anchor: "custom-build"), notice: "Thanks! We'll be in touch soon."
      return
    end

    if spam_rejected?
      prepare_form_retry
      render "home/index", status: :unprocessable_entity
      return
    end

    if @inquiry.save
      notify_shop(@inquiry)
      redirect_to root_path(anchor: "custom-build"), notice: "Thanks! We'll be in touch soon."
    else
      prepare_form_retry
      render "home/index", status: :unprocessable_entity
    end
  end

  private

  def inquiry_params
    params.require(:inquiry).permit(:name, :email, :phone, :message, :product_id, :website, :service)
  end

  def spam_params
    params.fetch(:inquiry, {}).permit(:form_token, :challenge_token, :challenge_answer)
  end

  def spam_rejected?
    timestamp_status = InquirySpamGuard.timestamp_status(spam_params[:form_token])
    if timestamp_status != :ok
      log_spam("time_trap:#{timestamp_status}")
      @inquiry.errors.add(:base, "Please take a moment and try sending your inquiry again.")
      return true
    end

    unless InquirySpamGuard.challenge_correct?(spam_params[:challenge_token], spam_params[:challenge_answer])
      log_spam("math_challenge")
      @inquiry.errors.add(:base, "Please answer the math question correctly.")
      return true
    end

    if InquirySpamGuard.too_many_urls?(@inquiry.message)
      log_spam("too_many_urls")
      @inquiry.errors.add(:message, "can include at most 2 links.")
      return true
    end

    if TurnstileVerifier.enabled? && !TurnstileVerifier.valid?(params["cf-turnstile-response"], remote_ip: request.remote_ip)
      log_spam("turnstile")
      @inquiry.errors.add(:base, "Please complete the spam check and try again.")
      return true
    end

    false
  end

  def prepare_form_retry
    @products = Product.all
    @products_by_category = @products.group_by(&:category)
    @inquiry_product = @inquiry.product
    @inquiry_form_token = InquirySpamGuard.issue_timestamp
    @inquiry_challenge = InquirySpamGuard.issue_challenge
  end

  def inquiry_rate_limited
    log_spam("rate_limit")
    redirect_to root_path(anchor: "custom-build"),
                alert: "Too many inquiries were sent from this connection. Please wait a few minutes and try again."
  end

  def notify_shop(inquiry)
    InquiryMailer.new_inquiry(inquiry).deliver_later
  rescue StandardError => error
    Rails.logger.error("[InquiryMailer] Failed to enqueue inquiry #{inquiry.id}: #{error.class}: #{error.message}")
  end

  def log_spam(reason)
    Rails.logger.warn("[InquirySpam] Rejected #{reason} from #{request.remote_ip}")
  end
end
