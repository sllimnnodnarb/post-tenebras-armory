require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get root_url
    assert_response :success
  end

  test "shop photos use the storage service URL" do
    product = products(:rifle)
    product.photos.attach(
      io: File.open(file_fixture("photo.jpg")),
      filename: "photo.jpg",
      content_type: "image/jpeg"
    )

    get root_url
    assert_response :success
    assert_select "img[src*='/rails/active_storage/blobs/redirect']", count: 0
    assert_select "img[src*='/rails/active_storage/disk']"
  end
end
