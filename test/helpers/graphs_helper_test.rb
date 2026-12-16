require "test_helper"

class GraphsHelperTest < ActionView::TestCase
  test "level colors blend from the empty color to the graph color" do
    graph = Graph.new(color: "#216e39")

    assert_equal GraphsHelper::EMPTY_SQUARE_COLOR, level_color(graph, 0)
    assert_equal "#216e39", level_color(graph, 4)
    assert_equal "#72a182", level_color(graph, 2)
  end
end
