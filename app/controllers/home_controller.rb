class HomeController < ApplicationController
  def index
    @products = Product.all
    @products_by_category = @products.group_by(&:category)
    @inquiry = Inquiry.new
    @inquiry_product = Product.find_by(id: params[:product_id]) if params[:product_id].present?

    if @inquiry_product
      @inquiry.product = @inquiry_product
      @inquiry.message = "I'm interested in the #{@inquiry_product.name}."
    end

    requested_service = params[:service].to_s
    @inquiry.service = requested_service if Inquiry::SERVICES.include?(requested_service)
  end
end
