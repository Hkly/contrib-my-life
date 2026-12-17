require "test_helper"

class GraphsHelperTest < ActionView::TestCase
  test "level colors blend from the empty color to the graph color" do
    graph = Graph.new(color: "#216e39")

    assert_equal "light-dark(#ebedf0, #2d333b)", level_color(graph, 0)
    assert_equal "light-dark(#216e39, #216e39)", level_color(graph, 4)
    assert_equal "light-dark(#72a182, #26563a)", level_color(graph, 2)
  end
end
