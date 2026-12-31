class HomeController < ApplicationController
 def index
  @products = Product.all
  @products_by_category = @products.group_by(&:category)
 end
end
