require "test_helper"

class InquiryTest < ActiveSupport::TestCase
  test "requires name, email, and message" do
    inquiry = Inquiry.new
    assert_not inquiry.valid?
    assert_includes inquiry.errors[:name], "can't be blank"
    assert_includes inquiry.errors[:email], "can't be blank"
    assert_includes inquiry.errors[:message], "can't be blank"
  end

  test "rejects invalid email addresses" do
    inquiry = Inquiry.new(name: "Ada", email: "not-an-email", message: "Need a rifle")
    assert_not inquiry.valid?
    assert_includes inquiry.errors[:email], "is invalid"
  end

  test "accepts a valid inquiry and defaults status to new" do
    inquiry = Inquiry.new(name: "Ada", email: "ada@example.com", message: "Need a rifle")
    assert inquiry.valid?
    assert inquiry.save
    assert_equal "new", inquiry.status
  end

  test "phone is optional" do
    inquiry = Inquiry.new(name: "Ada", email: "ada@example.com", message: "Need a rifle", phone: nil)
    assert inquiry.valid?
  end

  test "status must be new, contacted, or closed" do
    inquiry = Inquiry.new(name: "Ada", email: "ada@example.com", message: "Need a rifle", status: "spam")
    assert_not inquiry.valid?
    assert_includes inquiry.errors[:status], "is not included in the list"
  end

  test "service must be one of the listed options" do
    inquiry = Inquiry.new(name: "Ada", email: "ada@example.com", message: "Need a rifle", service: "Unknown")
    assert_not inquiry.valid?
    assert_includes inquiry.errors[:service], "is not included in the list"
  end

  test "nullifies product_id when the product is deleted" do
    product = products(:rifle)
    inquiry = Inquiry.create!(name: "Ada", email: "ada@example.com", message: "Interested", product: product)

    product.destroy

    assert_nil inquiry.reload.product_id
  end
end
