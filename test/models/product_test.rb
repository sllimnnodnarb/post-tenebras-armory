require "test_helper"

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
