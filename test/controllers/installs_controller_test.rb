require "test_helper"

class InstallsControllerTest < ActionDispatch::IntegrationTest
  test "requires authentication" do
    get install_path
    assert_redirected_to new_session_path
  end

  test "shows install steps and the app screenshot" do
    sign_in_as users(:one)
    get install_path
    assert_response :success
    assert_select "h2", text: "iPhone (Safari)"
    assert_select "h2", text: "Android (Chrome)"
    assert_select "img[src*='install-app-light']"
  end

  test "the account menu links to it" do
    sign_in_as users(:one)
    get today_path
    assert_select "header details a[href=?]", install_path, text: "Install app"
  end
end
