require "test_helper"

class Admin::ProductsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:admin)
    @product = products(:rifle)
  end

  test "redirects guests to login" do
    get admin_products_url
    assert_redirected_to new_user_session_url
  end

  test "rejects non-admin users" do
    sign_in users(:shopper)
    get admin_products_url
    assert_redirected_to root_url
  end

  test "index lists products with status" do
    sign_in @admin
    get admin_products_url
    assert_response :success
    assert_select "h1", "Listings"
    assert_select "td", text: /Vincens Tenebras/
    assert_select "td", text: /Field Hat/
  end

  test "admin thumbnails use the storage service URL" do
    sign_in @admin
    attach_photo(@product, "photo.jpg")

    get admin_products_url
    assert_response :success
    assert_select "img[src*='/rails/active_storage/blobs/redirect']", count: 0
    assert_select "img[src*='/rails/active_storage/disk']"
  end

  test "new form includes the photo drop zone" do
    sign_in @admin
    get new_admin_product_url
    assert_response :success
    assert_select "[data-controller='photo-uploader']"
    assert_select ".photo-dropzone"
    assert_select "textarea[placeholder='Comma separated list']", count: 2
    assert_select "p", text: "Each item becomes a bullet point."
    assert_select "textarea#product_variations"
    assert_select "p", text: /Other ways this rifle can be built/
  end

  test "admin show renders detail bullets" do
    sign_in @admin
    @product.update!(description: "Chassis: MDT HNT26 • Caliber: .22 Creedmoor")

    get admin_product_url(@product)
    assert_response :success
    assert_select "ul.product-details li", count: 2
    assert_select "ul.product-details strong", text: "Chassis"
  end

  test "creates a listing with photos" do
    sign_in @admin

    assert_difference("Product.count", 1) do
      post admin_products_url, params: {
        product: {
          name: "Night Watch",
          subtitle: "vigilans",
          description: "A compact hunting rifle.",
          variations: "Black chassis, Tungsten",
          price: 7200,
          category: "rifle",
          status: "active",
          photos: [ fixture_file_upload("photo.jpg", "image/jpeg") ]
        }
      }
    end

    product = Product.order(:created_at).last
    assert_redirected_to admin_products_url
    assert_equal "Night Watch", product.name
    assert_equal "Black chassis, Tungsten", product.variations
    assert product.photos.attached?
  end

  test "creating a listing still succeeds if job enqueue fails" do
    sign_in @admin
    adapter = ActiveJob::Base.queue_adapter
    adapter.singleton_class.alias_method :enqueue_without_failure, :enqueue
    adapter.define_singleton_method(:enqueue) do |*|
      raise ActiveJob::EnqueueError, "queue unavailable"
    end
    adapter.define_singleton_method(:enqueue_at) do |*|
      raise ActiveJob::EnqueueError, "queue unavailable"
    end

    assert_difference("Product.count", 1) do
      post admin_products_url, params: {
        product: {
          name: "Queue Safe Rifle",
          price: 5100,
          category: "rifle",
          status: "active",
          photos: [ fixture_file_upload("photo.jpg", "image/jpeg") ]
        }
      }
    end

    assert_redirected_to admin_products_url
    assert Product.find_by(name: "Queue Safe Rifle").photos.attached?
  ensure
    if adapter.singleton_class.instance_methods(false).include?(:enqueue_without_failure)
      adapter.singleton_class.alias_method :enqueue, :enqueue_without_failure
      adapter.singleton_class.remove_method :enqueue_without_failure
    end
    adapter.singleton_class.remove_method(:enqueue_at) if adapter.singleton_class.instance_methods(false).include?(:enqueue_at)
  end

  test "rejects invalid listing data" do
    sign_in @admin

    assert_no_difference("Product.count") do
      post admin_products_url, params: {
        product: { name: "", price: "", category: "" }
      }
    end

    assert_response :unprocessable_entity
    assert_select "[role='alert']"
  end

  test "updates a listing and photo order" do
    sign_in @admin
    attach_photo(@product, "photo.jpg")
    attach_photo(@product, "photo-alt.jpg")
    first, second = @product.photos.attachments.to_a

    patch admin_product_url(@product), params: {
      product: {
        name: "Vincens Tenebras",
        price: 9800,
        category: "rifle",
        status: "active",
        photo_sync: "1",
        existing_photo_ids: [ second.id, first.id ],
        photo_order: [ "attachment:#{second.id}", "attachment:#{first.id}" ]
      }
    }

    assert_redirected_to admin_products_url
    @product.reload
    assert_equal 9800, @product.price
    assert_equal [ second.id, first.id ], @product.photos.attachments.map(&:id)
  end

  test "keeps existing photos when adding another photo" do
    sign_in @admin
    attach_photo(@product, "photo.jpg")
    existing = @product.photos.attachments.first

    patch admin_product_url(@product), params: {
      product: {
        name: @product.name,
        price: @product.price,
        category: @product.category,
        status: @product.status,
        photo_sync: "1",
        existing_photo_ids: [ existing.id ],
        photos: [ fixture_file_upload("photo-alt.jpg", "image/jpeg") ],
        photo_order: [ "attachment:#{existing.id}" ]
      }
    }

    assert_redirected_to admin_products_url
    @product.reload
    assert_equal 2, @product.photos.count
    assert_includes @product.photos.attachments.map(&:id), existing.id
  end

  test "removes unchecked photos on update" do
    sign_in @admin
    attach_photo(@product, "photo.jpg")
    attach_photo(@product, "photo-alt.jpg")
    keep = @product.photos.attachments.first

    patch admin_product_url(@product), params: {
      product: {
        name: @product.name,
        price: @product.price,
        category: @product.category,
        status: @product.status,
        photo_sync: "1",
        existing_photo_ids: [ keep.id ],
        photo_order: [ "attachment:#{keep.id}" ]
      }
    }

    assert_redirected_to admin_products_url
    @product.reload
    assert_equal 1, @product.photos.count
    assert_equal keep.id, @product.photos.attachments.first.id
  end

  test "destroys a listing" do
    sign_in @admin

    assert_difference("Product.count", -1) do
      delete admin_product_url(@product)
    end

    assert_redirected_to admin_products_url
  end

  private

  def attach_photo(product, filename)
    product.photos.attach(
      io: File.open(file_fixture(filename)),
      filename: filename,
      content_type: "image/jpeg"
    )
  end
end
