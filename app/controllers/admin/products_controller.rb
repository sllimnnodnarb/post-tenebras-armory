class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: [:show, :edit, :update, :destroy]

  def index
    @products = Product.all
  end

 def show
    @product = Product.find(params[:id])
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to admin_products_path, notice: "Listing created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
  if params[:product][:photo_ids]
    photos_to_remove = @product.photos.where.not(id: params[:product][:photo_ids])
    photos_to_remove.each(&:purge)
  end

  if @product.update(product_params.except(:photo_ids))
    redirect_to admin_products_path, notice: "Listing updated."
  else
    render :edit, status: :unprocessable_entity
  end
end


  def destroy
    @product.destroy
    redirect_to admin_products_path, notice: "Listing deleted."
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end
  
  def product_params
    params.require(:product).permit(:name, :subtitle, :description, :price, :category, :status, photos: [], photo_ids: [])
  end
  
  

end