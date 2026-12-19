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

  test "labels the recent weeks based on the user's settings" do
    sign_in_as users(:one)

    get root_path
    assert_select "turbo-frame#today_graph_#{graphs(:pushups).id} [data-calendar-day-labels]", text: /Mon.*Wed.*Fri/m
    assert_select "turbo-frame#today_graph_#{graphs(:pushups).id} [data-calendar-month-labels]"

    users(:one).update!(show_day_labels: false, show_month_labels: false)
    get root_path
    assert_select "[data-calendar-day-labels]", count: 0
    assert_select "[data-calendar-month-labels]", count: 0
  end

  test "count graphs autosave with stepper buttons instead of a Save button" do
    sign_in_as users(:one)

    get root_path

    assert_select "turbo-frame#today_graph_#{graphs(:pushups).id} form[data-controller=count-autosave]" do
      assert_select "button[aria-label=Decrease]"
      assert_select "button[aria-label=Increase]"
      assert_select "[type=submit]", count: 0
    end
  end

  test "prompts to create a graph when there are none" do
    sign_in_as users(:two)
    users(:two).graphs.destroy_all

    get root_path
    assert_select "a[href=?]", new_graph_path
  end
end
