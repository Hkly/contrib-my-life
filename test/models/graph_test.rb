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

  test "strips spaces around the name" do
    assert_equal "Exercise", Graph.new(name: "  Exercise ").name
  end

  test "display name puts the emoji before the name" do
    graph = Graph.new(name: "Exercise", emoji: "🏋️")
    assert_equal "🏋️ Exercise", graph.display_name
    graph.emoji = nil
    assert_equal "Exercise", graph.display_name
  end

  test "orders activities by how often they were logged in the last 30 days" do
    graph = graphs(:exercise)
    graph.entries.delete_all
    stretching = graph.activities.create!(name: "Stretching", color: "#1a7f37")
    graph.entries.create!(logged_on: Date.current - 1, activity: stretching)
    graph.entries.create!(logged_on: Date.current - 2, activity: stretching)
    graph.entries.create!(logged_on: Date.current - 3, activity: activities(:lifting))
    graph.entries.create!(logged_on: Date.current - 40, activity: activities(:cardio))
    graph.entries.create!(logged_on: Date.current - 41, activity: activities(:cardio))
    graph.entries.create!(logged_on: Date.current, activity: activities(:cardio))

    assert_equal %w[Stretching Lifting Cardio], graph.activities_by_recent_use.map(&:name)
  end
end
