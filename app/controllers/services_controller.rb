class ServicesController < ApplicationController
  def show
    @preview_product = Product.where("name LIKE ?", "%Vincens Tenebras III%").order(:id).first ||
                       Product.where("name LIKE ?", "%Vincens Tenebras%").order(:id).first
  end
end
