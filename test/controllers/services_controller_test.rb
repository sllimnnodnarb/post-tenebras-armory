require "test_helper"

class ServicesControllerTest < ActionDispatch::IntegrationTest
  test "services page lists each service and links inquiries to the form" do
    get services_url
    assert_response :success
    assert_select "title", text: "Services · Post Tenebras Armory"
    assert_select "meta[name=description]"
    assert_select "h1", text: "Services"
    assert_select "h2", text: "Custom Rifle Builds"
    assert_select "h2", text: "FFL Transfers"
    assert_select "h2", text: "Rifle & Pistol Sales"
    assert_select "h2", text: "Suppressors"
    assert_select "h2", text: "Accessories"
    assert_select "h2", text: "Custom Match Ammunition"
    assert_select "h2", text: "Professional Certified Cerakote"
    assert_select "h2", text: "Laser Etching, Engraving & Porting"
    assert_select "h2", text: "Don't see what you need? Ask us."
    assert_select "a", text: "Talk to an Expert", minimum: 9
    assert_select "a[href='#{root_path(service: "Custom Rifle Builds", anchor: "custom-build")}']", text: "Talk to an Expert"
    assert_select "a[href='#{product_path(products(:rifle))}']", text: products(:rifle).name
    assert_select "nav[aria-label=Primary] a", text: "Services"
    assert_select "img[alt]"
    assert_select "img[loading=lazy]", minimum: 8
  end

  test "homepage inquiry form preselects a service from the query string" do
    get root_url(service: "Suppressors")
    assert_response :success
    assert_select "select[name='inquiry[service]'] option[selected=selected]", text: "Suppressors"
    assert_select "h3", text: "Talk to an Expert"
    assert_select "input[type=submit][value='Talk to an Expert']"
  end
end
