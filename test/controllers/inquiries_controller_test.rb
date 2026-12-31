require "test_helper"

class InquiriesControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @product = products(:rifle)
    @valid_params = {
      inquiry: {
        name: "Ada Lovelace",
        email: "ada@example.com",
        phone: "555-0100",
        message: "I'm interested in a custom rifle.",
        product_id: @product.id
      }
    }
  end

  test "creates an inquiry, emails the shop, and redirects to the form" do
    assert_difference("Inquiry.count", 1) do
      assert_enqueued_emails 1 do
        post inquiries_url, params: @valid_params
      end
    end

    inquiry = Inquiry.order(:id).last
    assert_equal "Ada Lovelace", inquiry.name
    assert_equal @product.id, inquiry.product_id
    assert_equal "new", inquiry.status
    assert_redirected_to root_path(anchor: "custom-build")
    follow_redirect!
    assert_response :success
    assert_select "[role=status]", text: "Thanks! We'll be in touch soon."
  end

  test "re-renders the homepage with errors and keeps input" do
    assert_no_difference("Inquiry.count") do
      post inquiries_url, params: { inquiry: { name: "", email: "bad", message: "" } }
    end

    assert_response :unprocessable_entity
    assert_select "#custom-build"
    assert_select "[role=alert]", text: /Please fix the following/
    assert_select "input[name='inquiry[email]'][value='bad']"
  end

  test "silently drops honeypot submissions" do
    assert_no_difference("Inquiry.count") do
      assert_no_enqueued_emails do
        post inquiries_url, params: {
          inquiry: @valid_params[:inquiry].merge(website: "http://spam.example")
        }
      end
    end

    assert_redirected_to root_path(anchor: "custom-build")
    follow_redirect!
    assert_select "[role=status]", text: "Thanks! We'll be in touch soon."
  end

  test "homepage prefills the form for a valid product" do
    get root_url(product_id: @product.id)
    assert_response :success
    assert_select "#custom-build"
    assert_select "p", text: "Inquiring about: #{@product.name}"
    assert_select "textarea[name='inquiry[message]']", text: "I'm interested in the #{@product.name}."
    assert_select "input[name='inquiry[product_id]'][value='#{@product.id}']"
  end

  test "buy now buttons point at the custom build form" do
    get root_url
    assert_response :success
    assert_select "a", text: "Buy Now", minimum: 2
    assert_select "a[href='#{root_path(product_id: @product.id, anchor: "custom-build")}']", text: "Buy Now"
    assert_select "a[href='#{root_path(anchor: "custom-build")}']", text: "Buy Now"
  end
end
