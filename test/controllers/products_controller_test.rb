require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get product_url(products(:rifle))
    assert_response :success
    assert_select "a[href='#{root_path(product_id: products(:rifle).id, anchor: "custom-build")}']", text: "Buy Now"
    assert_select "a[href='#{root_path(anchor: "builds")}']", text: "Back to Builds"
    assert_select "[data-controller='cerakote-finish']"
    assert_select ".cerakote-thumb", count: 4
    assert_select "#product-main-image"
  end

  test "cerakote switcher is omitted for other products" do
    get product_url(products(:sold_hat))
    assert_response :success
    assert_select "[data-controller='cerakote-finish']", count: 0
  end

  test "product details render as an escaped bullet list" do
    product = products(:rifle)
    product.update!(description: "Chassis: MDT HNT26, <script>alert(1)</script>, Barrel: 20 inch")

    get product_url(product)
    assert_response :success
    assert_select "ul.product-details li", count: 3
    assert_select "ul.product-details strong", text: "Chassis"
    assert_select "ul.product-details li", text: /MDT HNT26/
    assert_select "ul.product-details script", count: 0
    assert_includes response.body, "&lt;script&gt;alert(1)&lt;/script&gt;"
  end

  test "available variations render as bullets and hide when blank" do
    product = products(:rifle)
    product.update!(variations: "Black chassis, Tungsten • 20 inch barrel")

    get product_url(product)
    assert_response :success
    assert_select "h2", text: "Available Variations"
    assert_select "ul.product-details", count: 2
    assert_select "ul.product-details li", text: "Black chassis"
    assert_select "ul.product-details li", text: "20 inch barrel"

    product.update!(variations: "  , • \n ")
    get product_url(product)
    assert_response :success
    assert_select "h2", text: "Available Variations", count: 0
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
