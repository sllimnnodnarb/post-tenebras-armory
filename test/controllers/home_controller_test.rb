require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get root_url
    assert_response :success
    assert_select "#builds"
    assert_select "#reviews"
    assert_select "#custom-build"
    assert_select "a[href='mailto:info@posttenebrasarmory.com']"
    assert_select "a[href*='yourpage']", count: 0
    assert_select "a[href^='sms:']", count: 0
    assert_select "a[aria-label='Facebook']", count: 0
    assert_select "a[aria-label='Instagram']", count: 0
    assert_select "a[aria-label='X']", count: 0
    assert_select "#lightbox [data-controller='cerakote-finish']"
    assert_select "#lightbox .cerakote-thumb", count: 4
    assert_select "#lightbox .cerakote-switcher-label", text: "Cerakote finish options"
    assert_select "button[aria-label='View Vincens Tenebras finish options']"
  end

  test "footer social links render only when env urls are set" do
    original = {
      "FACEBOOK_URL" => ENV["FACEBOOK_URL"],
      "INSTAGRAM_URL" => ENV["INSTAGRAM_URL"],
      "X_URL" => ENV["X_URL"]
    }
    ENV["FACEBOOK_URL"] = "https://facebook.com/posttenebras"
    ENV["INSTAGRAM_URL"] = "https://instagram.com/posttenebras"
    ENV["X_URL"] = "https://x.com/posttenebras"

    get root_url
    assert_response :success
    assert_select "a[aria-label='Facebook'][href='https://facebook.com/posttenebras']"
    assert_select "a[aria-label='Instagram'][href='https://instagram.com/posttenebras']"
    assert_select "a[aria-label='X'][href='https://x.com/posttenebras']"
  ensure
    original.each { |key, value| ENV[key] = value }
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
