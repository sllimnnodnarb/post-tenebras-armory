require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get product_url(products(:rifle))
    assert_response :success
  end
end
