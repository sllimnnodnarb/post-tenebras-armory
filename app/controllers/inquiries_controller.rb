class InquiriesController < ApplicationController
  def create
    @inquiry = Inquiry.new(inquiry_params)
    @inquiry.product_id = nil unless Product.exists?(id: @inquiry.product_id)

    if @inquiry.honeypot_filled?
      redirect_to root_path(anchor: "custom-build"), notice: "Thanks! We'll be in touch soon."
      return
    end

    if @inquiry.save
      notify_shop(@inquiry)
      redirect_to root_path(anchor: "custom-build"), notice: "Thanks! We'll be in touch soon."
    else
      load_home_assigns
      render "home/index", status: :unprocessable_entity
    end
  end

  private

  def inquiry_params
    params.require(:inquiry).permit(:name, :email, :phone, :message, :product_id, :website)
  end

  def load_home_assigns
    @products = Product.all
    @products_by_category = @products.group_by(&:category)
    @inquiry_product = @inquiry.product
  end

  def notify_shop(inquiry)
    InquiryMailer.new_inquiry(inquiry).deliver_later
  rescue StandardError => error
    Rails.logger.error("[InquiryMailer] Failed to enqueue inquiry #{inquiry.id}: #{error.class}: #{error.message}")
  end
end
