require "test_helper"

class ProductCerakoteTest < ActiveSupport::TestCase
  test "vincens tenebras offers cerakote finish options" do
    assert products(:rifle).cerakote_finish_options?
    assert_not products(:sold_hat).cerakote_finish_options?
  end
end

class ProductTest < ActiveSupport::TestCase
  test "requires name, price, and category" do
    product = Product.new
    assert_not product.valid?
    assert_includes product.errors[:name], "can't be blank"
    assert_includes product.errors[:price], "can't be blank"
    assert_includes product.errors[:category], "can't be blank"
  end

  test "rejects unsupported photo types" do
    product = products(:rifle)
    product.photos.attach(
      io: File.open(file_fixture("notes.txt")),
      filename: "notes.txt",
      content_type: "text/plain"
    )

    assert_not product.valid?
    assert_includes product.errors[:photos], "must be a JPEG, PNG, WebP, or GIF"
  end

  test "rejects photos larger than 10 MB" do
    product = products(:rifle)
    product.photos.attach(
      io: File.open(file_fixture("photo.jpg")),
      filename: "photo.jpg",
      content_type: "image/jpeg"
    )
    product.photos.first.blob.update!(byte_size: 11.megabytes)

    assert_not product.valid?
    assert_includes product.errors[:photos], "must be smaller than 10 MB"
  end

  test "detail items split on commas, bullets, and newlines" do
    product = Product.new(description: "Chassis: MDT HNT26, Caliber: .22 Creedmoor • Barrel: 20 inch\nAction: Defiance Ruckus")

    assert_equal [
      "Chassis: MDT HNT26",
      "Caliber: .22 Creedmoor",
      "Barrel: 20 inch",
      "Action: Defiance Ruckus"
    ], product.detail_items
  end

  test "variation items use the same list parsing" do
    product = Product.new(variations: "Black chassis, Tungsten • .22 Creedmoor\n\n 20 inch barrel , ")

    assert_equal [ "Black chassis", "Tungsten", ".22 Creedmoor", "20 inch barrel" ], product.variation_items
  end

  test "detail items drop blanks and keep raw html as text" do
    product = Product.new(description: "  Chassis: MDT  , , • \n <script>alert(1)</script> , Weight: 12.4 lbs  ")

    assert_equal [ "Chassis: MDT", "<script>alert(1)</script>", "Weight: 12.4 lbs" ], product.detail_items
    assert_equal [ "Chassis", "MDT" ], product.detail_item_parts("Chassis: MDT")
    assert_equal [ nil, "No label" ], product.detail_item_parts("No label")
  end

  test "cover photo is the first photo in position order" do
    product = products(:rifle)
    attach_photo(product, "photo.jpg")
    attach_photo(product, "photo-alt.jpg")

    product.photos.attachments.first.update!(position: 1)
    product.photos.attachments.second.update!(position: 0)
    product.reload

    assert_equal "photo-alt.jpg", product.cover_photo.filename.to_s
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
