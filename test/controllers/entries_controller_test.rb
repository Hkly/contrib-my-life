require "test_helper"

class EntriesControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "edit renders the editor frame" do
    get edit_graph_entry_path(graphs(:pushups), Date.current.iso8601)
    assert_response :success
    assert_select "turbo-frame#entry_editor"
  end

  test "edit links to the previous and next days" do
    graph = graphs(:pushups)
    get edit_graph_entry_path(graph, 3.days.ago.to_date.iso8601)
    assert_select "a#previous_day[href=?]", edit_graph_entry_path(graph, 4.days.ago.to_date.iso8601)
    assert_select "a#next_day[href=?]", edit_graph_entry_path(graph, 2.days.ago.to_date.iso8601)
    assert_select "[data-controller=selected-square][data-selected-square-square-id-value=?]", "graph_#{graph.id}_#{3.days.ago.to_date.iso8601}"
    assert_select "#entry_today_label", count: 0
  end

  test "edit disables the next day link on today" do
    get edit_graph_entry_path(graphs(:pushups), Date.current.iso8601)
    assert_select "a#next_day", count: 0
    assert_select "span#next_day[aria-disabled=true]"
    assert_select "#entry_today_label", text: "Today"
  end

  test "edit makes the selected activity clear the day" do
    entry = entries(:yesterday_lifting)
    get edit_graph_entry_path(graphs(:exercise), entry.logged_on.iso8601)
    assert_select "button[aria-pressed=true][name=_method][value=delete]", text: "Lifting"
    assert_select "button[aria-pressed=false][name='entry[activity_id]'][value=?]", activities(:cardio).id.to_s
  end

  test "update creates an entry for a new day and replaces its square" do
    assert_difference "Entry.count", 1 do
      patch graph_entry_path(graphs(:pushups), Date.current.iso8601), params: { entry: { count: 5 } }, as: :turbo_stream
    end

    assert_response :success
    assert_turbo_stream action: :update, target: "graph_#{graphs(:pushups).id}_calendar"
    assert_equal 5, graphs(:pushups).entries.find_by(logged_on: Date.current).count
  end

  test "update changes the activity for an existing day" do
    entry = entries(:yesterday_lifting)

    assert_no_difference "Entry.count" do
      patch graph_entry_path(graphs(:exercise), entry.logged_on.iso8601), params: { entry: { activity_id: activities(:cardio).id } }, as: :turbo_stream
    end
    assert_equal activities(:cardio), entry.reload.activity
    square_id = "graph_#{graphs(:exercise).id}_#{entry.logged_on.iso8601}"
    assert_turbo_stream action: :replace, target: square_id do
      assert_select "a##{square_id}[style*=?]", activities(:cardio).color
    end
    assert_select "turbo-stream[target=?]", "graph_#{graphs(:exercise).id}_calendar", count: 0
  end

  test "destroy on an activity graph replaces only the cleared square" do
    entry = entries(:yesterday_lifting)

    delete graph_entry_path(graphs(:exercise), entry.logged_on.iso8601), as: :turbo_stream

    assert_turbo_stream action: :replace, target: "graph_#{graphs(:exercise).id}_#{entry.logged_on.iso8601}" do
      assert_select "a[title$=?]", "No entry"
    end
  end

  test "update with an invalid count" do
    patch graph_entry_path(graphs(:pushups), Date.current.iso8601), params: { entry: { count: 0 } }
    assert_response :unprocessable_entity
  end

  test "destroy clears the day" do
    entry = entries(:yesterday_pushups)

    assert_difference "Entry.count", -1 do
      delete graph_entry_path(graphs(:pushups), entry.logged_on.iso8601), as: :turbo_stream
    end
    assert_turbo_stream action: :update, target: "graph_#{graphs(:pushups).id}_calendar"
  end

  test "an invalid date is not found" do
    get edit_graph_entry_path(graphs(:pushups), "not-a-date")
    assert_response :not_found
  end

  test "can't log on another user's graph" do
    patch graph_entry_path(graphs(:reading), Date.current.iso8601), params: { entry: { count: 1 } }
    assert_response :not_found
  end

  test "today follows the user's time zone" do
    users(:one).update!(time_zone: "Pacific Time (US & Canada)")

    travel_to Time.utc(2026, 12, 17, 3) do # Dec 16, 7 PM in Los Angeles
      patch graph_entry_path(graphs(:pushups), "2026-12-17"), params: { entry: { count: 1 } }
      assert_response :unprocessable_entity

      patch graph_entry_path(graphs(:pushups), "2026-12-16"), params: { entry: { count: 1 } }
      assert_redirected_to graphs(:pushups)
    end
  end

  test "update from a Today card returns the card" do
    graph = graphs(:pushups)
    patch graph_entry_path(graph, Date.current.iso8601), params: { entry: { count: 7 } }, headers: { "Turbo-Frame" => "today_graph_#{graph.id}" }

    assert_response :success
    assert_select "turbo-frame#today_graph_#{graph.id}", text: /Logged: 7/
    assert_select "turbo-frame turbo-stream[action=update][target=toasts]"
    assert_includes response.body, "Saved."
  end

  test "invalid update from a Today card re-renders the card with errors" do
    graph = graphs(:pushups)
    patch graph_entry_path(graph, Date.current.iso8601), params: { entry: { count: 0 } }, headers: { "Turbo-Frame" => "today_graph_#{graph.id}" }

    assert_response :unprocessable_entity
    assert_select "turbo-frame#today_graph_#{graph.id}", text: /Not logged yet/
  end

  test "destroy from a Today card returns the cleared card" do
    graph = graphs(:pushups)
    graph.entries.create!(logged_on: Date.current, count: 3)
    delete graph_entry_path(graph, Date.current.iso8601), headers: { "Turbo-Frame" => "today_graph_#{graph.id}" }

    assert_select "turbo-frame#today_graph_#{graph.id}", text: /Not logged yet/
    assert_select "turbo-frame turbo-stream[action=update][target=toasts]"
    assert_includes response.body, "Cleared."
  end
end
