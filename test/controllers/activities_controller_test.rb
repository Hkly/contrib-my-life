require "test_helper"

class ActivitiesControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "new starts with a default color no activity uses yet" do
    activities(:cardio).update!(color: "#8250df")
    get new_graph_activity_path(graphs(:exercise))
    assert_select "input[type=color][name='activity[color]'][value='#0969da']"
  end

  test "create" do
    assert_difference "graphs(:exercise).activities.count", 1 do
      post graph_activities_path(graphs(:exercise)), params: { activity: { name: "Stretching", color: "#8250df" } }
    end
    assert_redirected_to graph_path(graphs(:exercise))
  end

  test "create with a duplicate name" do
    assert_no_difference "Activity.count" do
      post graph_activities_path(graphs(:exercise)), params: { activity: { name: "Lifting", color: "#8250df" } }
    end
    assert_response :unprocessable_entity
  end

  test "count graphs can't have activities" do
    get new_graph_activity_path(graphs(:pushups))
    assert_redirected_to graph_path(graphs(:pushups))
  end

  test "update changes the color" do
    patch graph_activity_path(graphs(:exercise), activities(:lifting)), params: { activity: { color: "#000000" } }
    assert_equal "#000000", activities(:lifting).reload.color
  end

  test "edit offers delete" do
    get edit_graph_activity_path(graphs(:exercise), activities(:lifting))
    assert_select "form[action='#{graph_activity_path(graphs(:exercise), activities(:lifting))}'] input[name=_method][value=delete]"
  end

  test "destroy also clears the days logged with it" do
    assert_difference [ "Activity.count", "Entry.count" ], -1 do
      delete graph_activity_path(graphs(:exercise), activities(:lifting))
    end
    assert_redirected_to graph_path(graphs(:exercise))
  end

  test "can't change another user's graph" do
    post graph_activities_path(graphs(:reading)), params: { activity: { name: "Fiction", color: "#000000" } }
    assert_response :not_found
  end
end
