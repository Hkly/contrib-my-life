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

  test "emoji is optional and must be a single emoji" do
    graph = graphs(:pushups)
    graph.emoji = "  "
    assert graph.valid?
    assert_nil graph.emoji

    [ "🏋️", "👩‍💻", "🇯🇵" ].each do |emoji|
      graph.emoji = emoji
      assert graph.valid?, "#{emoji} should be valid"
    end

    [ "a", "🏃🏃" ].each do |emoji|
      graph.emoji = emoji
      assert_not graph.valid?, "#{emoji} should be invalid"
      assert_includes graph.errors[:emoji], "must be a single emoji"
    end
  end

  test "display name puts the emoji before the name" do
    graph = Graph.new(name: "Exercise", emoji: "🏋️")
    assert_equal "🏋️ Exercise", graph.display_name
    graph.emoji = nil
    assert_equal "Exercise", graph.display_name
  end
end
