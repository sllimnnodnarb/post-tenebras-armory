class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: [ :show, :edit, :update, :destroy ]

  def index
    @products = Product.with_attached_photos.order(updated_at: :desc)
  end

  def show
  end

  def new
    @product = Product.new(status: "active")
  end

  def create
    @product = Product.new(product_params)
    attach_submitted_photos(@product)

    if @product.save
      persist_photo_order!
      redirect_to admin_products_path, notice: "Listing created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    previous_photo_ids = @product.photos.attachments.map(&:id)

    if @product.update(product_params)
      attach_submitted_photos(@product)
      purge_removed_photos!(previous_photo_ids)
      persist_photo_order!
      redirect_to admin_products_path, notice: "Listing updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy
    redirect_to admin_products_path, notice: "Listing deleted.", status: :see_other
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :subtitle, :description, :variations, :price, :category, :status)
  end

  def submitted_photos
    Array(params.dig(:product, :photos)).compact_blank
  end

  def attach_submitted_photos(product)
    photos = submitted_photos
    product.photos.attach(photos) if photos.any?
  end

  def purge_removed_photos!(previous_photo_ids)
    return unless params[:product]&.key?(:photo_sync)

    keep_ids = Array(params.dig(:product, :existing_photo_ids)).map(&:to_i)

    @product.photos.attachments.each do |attachment|
      next unless previous_photo_ids.include?(attachment.id)
      next if keep_ids.include?(attachment.id)

      attachment.purge
    end

    @product.association(:photos_attachments).reload
    @product.association(:photos_blobs).reload
  end

  def persist_photo_order!
    tokens = Array(params.dig(:product, :photo_order)).reject(&:blank?)
    return if tokens.empty?

    attachments = @product.photos.attachments.includes(:blob).to_a
    by_id = attachments.index_by(&:id)
    by_signed_id = attachments.index_by { |attachment| attachment.blob.signed_id }

    tokens.each_with_index do |token, index|
      kind, value = token.to_s.split(":", 2)
      attachment = kind == "attachment" ? by_id[value.to_i] : by_signed_id[value]
      attachment&.update_column(:position, index)
    end
  end
end
