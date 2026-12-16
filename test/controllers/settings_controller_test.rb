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
end
