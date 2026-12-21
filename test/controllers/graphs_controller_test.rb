require "test_helper"

class GraphsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "index requires sign in" do
    sign_out
    get graphs_path
    assert_redirected_to new_session_path
  end

  test "index lists only the current user's graphs" do
    get graphs_path
    assert_response :success
    assert_select "#graph_#{graphs(:exercise).id}"
    assert_select "#graph_#{graphs(:reading).id}", count: 0
  end

  test "index shows a legend of activities for activity graphs" do
    get graphs_path
    assert_select "#graph_#{graphs(:exercise).id} [aria-label=Legend] li", text: activities(:lifting).name
  end

  test "show renders the calendar" do
    get graph_path(graphs(:pushups))
    assert_response :success
    assert_select "##{"graph_#{graphs(:pushups).id}_#{Date.current.iso8601}"}"
  end

  test "show has the phone top bar and the Graphs tab selected" do
    get graph_path(graphs(:pushups))
    assert_select "header a[href=?]", graphs_path, text: "Graphs"
    assert_select "header a[href=?]", edit_graph_path(graphs(:pushups)), text: "Edit"
    assert_select "nav[aria-label=Main] a[aria-current=page]", text: "Graphs"
  end

  test "show labels the calendar based on the user's settings" do
    get graph_path(graphs(:pushups))
    assert_select "[data-calendar-day-labels]", text: /Mon.*Wed.*Fri/m
    assert_select "[data-calendar-month-labels]"

    graphs(:pushups).user.update!(show_day_labels: false, show_month_labels: false)
    get graph_path(graphs(:pushups))
    assert_select "[data-calendar-day-labels]", count: 0
    assert_select "[data-calendar-month-labels]", count: 0
  end

  test "show dots the first of each month only when the user turns it on" do
    dotted = "[class*='after:size-1']"
    get graph_path(graphs(:pushups))
    assert_select dotted, count: 0

    graphs(:pushups).user.update!(show_month_start_dots: true)
    get graph_path(graphs(:pushups))
    assert_select dotted, minimum: 1 do |squares|
      assert squares.all? { |square| square["id"].end_with?("-01") }
    end
  end

  test "show opens today's form when today has no entry" do
    get graph_path(graphs(:pushups))
    assert_select "turbo-frame#entry_editor form[action=?]", graph_entry_path(graphs(:pushups), Date.current.iso8601)
  end

  test "show prompts to pick a day once today is logged" do
    graphs(:pushups).entries.create!(logged_on: Date.current, count: 3)
    get graph_path(graphs(:pushups))
    assert_select "turbo-frame#entry_editor form", count: 0
    assert_select "turbo-frame#entry_editor", text: /Click a square/
  end

  test "can't see another user's graph" do
    get graph_path(graphs(:reading))
    assert_response :not_found
  end

  test "create" do
    assert_difference "users(:one).graphs.count", 1 do
      post graphs_path, params: { graph: { name: "Water", mode: "count", color: "#0969da" } }
    end
    assert_redirected_to graph_path(Graph.last)
  end

  test "create with invalid params" do
    assert_no_difference "Graph.count" do
      post graphs_path, params: { graph: { name: "", mode: "count", color: "#0969da" } }
    end
    assert_response :unprocessable_entity
  end

  test "create an activity graph with its activities, skipping blank rows" do
    assert_difference "Activity.count", 2 do
      post graphs_path, params: { graph: { name: "Exercise", mode: "activity", color: "#216e39", activities_attributes: {
        "0" => { name: "Lifting", color: "#cf222e" },
        "1" => { name: " ", color: "#0969da" },
        "2" => { name: "Cardio", color: "#8250df" }
      } } }
    end

    graph = Graph.last
    assert_redirected_to graph_path(graph)
    assert_equal [ [ "Cardio", "#8250df" ], [ "Lifting", "#cf222e" ] ], graph.activities.pluck(:name, :color)
  end

  test "create an activity graph with no activities" do
    assert_difference "Graph.count", 1 do
      post graphs_path, params: { graph: { name: "Exercise", mode: "activity", color: "#216e39" } }
    end
    assert_empty Graph.last.activities
  end

  test "create rejects activities on a count graph" do
    assert_no_difference "Graph.count" do
      post graphs_path, params: { graph: { name: "Water", mode: "count", color: "#0969da", activities_attributes: { "0" => { name: "Glass", color: "#0969da" } } } }
    end
    assert_response :unprocessable_entity
  end

  test "create rejects activities with the same name, ignoring case" do
    assert_no_difference [ "Graph.count", "Activity.count" ] do
      post graphs_path, params: { graph: { name: "Exercise", mode: "activity", color: "#216e39", activities_attributes: {
        "0" => { name: "Lifting", color: "#cf222e" },
        "1" => { name: "lifting ", color: "#0969da" }
      } } }
    end
    assert_response :unprocessable_entity
    assert_select "li", text: "Activities must have different names"
    assert_select "input[name='graph[activities_attributes][1][name]'][value='lifting ']"
  end

  test "update sets the emoji shown before the name" do
    patch graph_path(graphs(:pushups)), params: { graph: { emoji: "💪" } }
    assert_redirected_to graph_path(graphs(:pushups))
    assert_equal "💪", graphs(:pushups).reload.emoji

    get graphs_path
    assert_select "a", text: "💪 #{graphs(:pushups).name}"
  end

  test "only count graphs have a square color" do
    get edit_graph_path(graphs(:pushups))
    assert_select "input[name='graph[color]']"

    get edit_graph_path(graphs(:exercise))
    assert_select "input[name='graph[color]']", count: 0
  end

  test "update ignores mode changes" do
    patch graph_path(graphs(:pushups)), params: { graph: { name: "Pull-ups", mode: "activity" } }

    assert_redirected_to graph_path(graphs(:pushups))
    assert_equal "Pull-ups", graphs(:pushups).reload.name
    assert graphs(:pushups).mode_count?
  end

  test "the delete button is on the edit page, not the graph page" do
    get graph_path(graphs(:pushups))
    assert_select "form[action=?] button", graph_path(graphs(:pushups)), count: 0

    get edit_graph_path(graphs(:pushups))
    assert_select "form[action=?] button", graph_path(graphs(:pushups)), text: "Delete graph"
  end

  test "destroy" do
    assert_difference "Graph.count", -1 do
      delete graph_path(graphs(:pushups))
    end
    assert_redirected_to graphs_path
  end
end
