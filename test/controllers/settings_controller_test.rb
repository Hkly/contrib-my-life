require "test_helper"

class SettingsControllerTest < ActionDispatch::IntegrationTest
  test "requires authentication" do
    get edit_settings_path
    assert_redirected_to new_session_path
  end

  test "edit shows the time zone" do
    sign_in_as users(:one)
    get edit_settings_path
    assert_response :success
    assert_select "select[name='user[time_zone]']"
  end

  test "edit shows the account and a way to sign out" do
    sign_in_as users(:one)
    get edit_settings_path
    assert_select "section", text: /Signed in as #{users(:one).email_address}/
    assert_select "section form[action=?] button", session_path, text: "Sign out"
  end

  test "update changes the time zone" do
    sign_in_as users(:one)
    patch settings_path, params: { user: { time_zone: "Hawaii" } }
    assert_redirected_to edit_settings_path
    assert_equal "Hawaii", users(:one).reload.time_zone
  end

  test "update with an invalid time zone" do
    sign_in_as users(:one)
    patch settings_path, params: { user: { time_zone: "Nowhere" } }
    assert_response :unprocessable_entity
    assert_equal "UTC", users(:one).reload.time_zone
  end

  test "update changes the theme and the page uses it" do
    sign_in_as users(:one)
    get edit_settings_path
    assert_select "html[data-theme=system]"

    patch settings_path, params: { user: { theme: "dark" } }
    assert_redirected_to edit_settings_path
    assert_equal "dark", users(:one).reload.theme

    follow_redirect!
    assert_select "html[data-theme=dark]"
    assert_select "input[type=radio][name='user[theme]'][value=dark][checked]"
  end

  test "update rejects an unknown theme" do
    sign_in_as users(:one)
    patch settings_path, params: { user: { theme: "neon" } }
    assert_response :unprocessable_entity
    assert_equal "system", users(:one).reload.theme
  end

  test "update turns graph labels off" do
    sign_in_as users(:one)
    patch settings_path, params: { user: { show_day_labels: "0", show_month_labels: "0" } }
    assert_redirected_to edit_settings_path

    user = users(:one).reload
    assert_not user.show_day_labels?
    assert_not user.show_month_labels?
  end

  test "update turns month start dots on" do
    sign_in_as users(:one)
    patch settings_path, params: { user: { show_month_start_dots: "1" } }
    assert users(:one).reload.show_month_start_dots?
  end
end
