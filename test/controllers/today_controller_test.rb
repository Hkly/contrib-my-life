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

  test "clear day sits in the count row and is left out of activity cards" do
    sign_in_as users(:one)
    graphs(:pushups).entries.create!(logged_on: Date.current, count: 12)
    graphs(:exercise).entries.create!(logged_on: Date.current, activity: activities(:lifting))

    get root_path

    assert_select "turbo-frame#today_graph_#{graphs(:pushups).id} form[data-controller=count-autosave] button[name=_method][value=delete]", text: "Clear day"
    assert_select "turbo-frame#today_graph_#{graphs(:exercise).id} button", text: "Clear day", count: 0
  end

  test "prompts to create a graph when there are none" do
    sign_in_as users(:two)
    users(:two).graphs.destroy_all

    get root_path
    assert_select "a[href=?]", new_graph_path
  end

  test "switches between the card and compact layouts" do
    sign_in_as users(:one)

    get root_path
    assert_select "button[aria-pressed=true][aria-label=Cards]"

    patch today_layout_path, params: { today_layout: "compact" }
    assert_redirected_to today_path
    assert_equal "compact", cookies[:today_layout]

    patch today_layout_path, params: { today_layout: "bogus" }
    assert_equal "compact", cookies[:today_layout]

    get root_path
    assert_select "button[aria-pressed=true][aria-label=Compact]"
  end

  test "compact layout shows one row per graph with only today's controls" do
    sign_in_as users(:one)
    patch today_layout_path, params: { today_layout: "compact" }

    get root_path

    assert_select "article", count: 0
    assert_select "[data-calendar-day-labels]", count: 0
    assert_select "turbo-frame#today_graph_#{graphs(:pushups).id} [role=img] > div[title]", count: TodayHelper::COMPACT_RECENT_DAYS
    assert_select "turbo-frame#today_graph_#{graphs(:pushups).id} [role=img] > div:last-child[title^=?]", I18n.l(Date.current, format: :long)
    assert_select "turbo-frame#today_graph_#{graphs(:pushups).id} form[data-count-autosave-clearable-value=true]" do
      assert_select "input[type=number]:not([required])"
      assert_select "button[aria-label=Increase]", count: 0
    end
  end

  test "compact activity rows show the three most logged activities and the rest under More" do
    graph = graphs(:exercise)
    stretching = graph.activities.create!(name: "Stretching", color: "#1a7f37")
    yoga = graph.activities.create!(name: "Yoga", color: "#8250df")
    graph.entries.create!(logged_on: Date.current - 2, activity: yoga)
    graph.entries.create!(logged_on: Date.current - 3, activity: yoga)
    sign_in_as users(:one)
    patch today_layout_path, params: { today_layout: "compact" }

    get root_path
    assert_equal %w[Yoga Lifting Cardio], compact_activity_names(graph)
    assert_select "turbo-frame#today_graph_#{graph.id} details button", text: "Stretching"

    graph.entries.create!(logged_on: Date.current, activity: stretching)
    get root_path
    assert_equal %w[Yoga Lifting Stretching], compact_activity_names(graph)
    assert_select "turbo-frame#today_graph_#{graph.id} button[aria-pressed=true][name=_method][value=delete]", text: "Stretching"
    assert_select "turbo-frame#today_graph_#{graph.id} details button", text: "Cardio"
  end

  private
    def compact_activity_names(graph)
      css_select("turbo-frame#today_graph_#{graph.id} [role=group] > button").map { |button| button.text.strip }
    end
end
