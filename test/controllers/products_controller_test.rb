require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get product_url(products(:rifle))
    assert_response :success
  end

  test "product photos use the storage service URL" do
    product = products(:rifle)
    product.photos.attach(
      io: File.open(file_fixture("photo.jpg")),
      filename: "photo.jpg",
      content_type: "image/jpeg"
    )

    get product_url(product)
    assert_response :success
    assert_select "img[src*='/rails/active_storage/blobs/redirect']", count: 0
    assert_select "img[src*='/rails/active_storage/disk']"
  end
end
