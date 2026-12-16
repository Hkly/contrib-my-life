require "test_helper"

class TodayControllerTest < ActionDispatch::IntegrationTest
  test "requires sign in" do
    get root_path
    assert_redirected_to new_session_path
  end

  test "shows a card with today's form for each of the user's graphs" do
    sign_in_as users(:one)
    graphs(:pushups).entries.create!(logged_on: Date.current, count: 12)

    get root_path

    assert_response :success
    assert_select "turbo-frame#today_graph_#{graphs(:exercise).id}", text: /Not logged yet/
    assert_select "turbo-frame#today_graph_#{graphs(:pushups).id}", text: /Logged: 12/
    assert_select "turbo-frame#today_graph_#{graphs(:reading).id}", count: 0
    assert_select "turbo-frame#today_graph_#{graphs(:pushups).id} form[action=?]", graph_entry_path(graphs(:pushups), Date.current.iso8601)
  end

  test "prompts to create a graph when there are none" do
    sign_in_as users(:two)
    users(:two).graphs.destroy_all

    get root_path
    assert_select "a[href=?]", new_graph_path
  end
end
