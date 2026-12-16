require "test_helper"

class GraphTest < ActiveSupport::TestCase
  test "requires a hex color" do
    graph = users(:one).graphs.new(name: "Water", mode: "count", color: "green")
    assert_not graph.valid?
    assert_includes graph.errors[:color], "must be a hex color like #216e39"
  end

  test "rejects an unknown mode" do
    graph = users(:one).graphs.new(name: "Water", mode: "minutes", color: "#216e39")
    assert_not graph.valid?
    assert_includes graph.errors[:mode], "is not included in the list"
  end

  test "mode can't change after creation" do
    assert_raises(ActiveRecord::ReadonlyAttributeError) { graphs(:pushups).update(mode: "activity") }
  end
end
