class InquiryMailer < ApplicationMailer
  def new_inquiry(inquiry)
    @inquiry = inquiry
    @product = inquiry.product

    mail(
      to: Inquiry.recipient_email,
      from: sender_email,
      reply_to: inquiry.email,
      subject: "New inquiry from #{inquiry.name}"
    )
  end

  private

  def sender_email
    ENV["SMTP_USERNAME"].presence || Inquiry.recipient_email
  end
end
