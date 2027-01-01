require "test_helper"

class Admin::InquiriesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:admin)
    @inquiry = Inquiry.create!(
      name: "Ada Lovelace",
      email: "ada@example.com",
      phone: "555-0100",
      message: "Need a custom rifle.",
      product: products(:rifle),
      service: "Suppressors"
    )
  end

  test "redirects guests to login" do
    get admin_inquiries_url
    assert_redirected_to new_user_session_url
  end

  test "rejects non-admin users" do
    sign_in users(:shopper)
    get admin_inquiries_url
    assert_redirected_to root_url
  end

  test "admin can list, view, update, and delete inquiries" do
    sign_in @admin

    get admin_inquiries_url
    assert_response :success
    assert_select "h1", text: "Inquiries"
    assert_select "td", text: /Ada Lovelace/
    assert_select "td", text: "Suppressors"
    assert_select "nav a", text: /Inquiries/

    get admin_inquiry_url(@inquiry)
    assert_response :success
    assert_select "h1", text: "Ada Lovelace"
    assert_select "p", text: "Need a custom rifle."
    assert_select "dd", text: "Suppressors"

    patch admin_inquiry_url(@inquiry), params: { inquiry: { status: "contacted" } }
    assert_redirected_to admin_inquiry_url(@inquiry)
    assert_equal "contacted", @inquiry.reload.status

    assert_difference("Inquiry.count", -1) do
      delete admin_inquiry_url(@inquiry)
    end
    assert_redirected_to admin_inquiries_url
  end

  test "guest cannot update or destroy inquiries" do
    patch admin_inquiry_url(@inquiry), params: { inquiry: { status: "closed" } }
    assert_redirected_to new_user_session_url
    assert_equal "new", @inquiry.reload.status

    assert_no_difference("Inquiry.count") do
      delete admin_inquiry_url(@inquiry)
    end
    assert_redirected_to new_user_session_url
  end
end
