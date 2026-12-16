require "test_helper"

class EntryTest < ActiveSupport::TestCase
  test "count graphs require a positive whole count" do
    entry = graphs(:pushups).entries.new(logged_on: Date.current, count: 0)
    assert_not entry.valid?
    assert_includes entry.errors[:count], "must be greater than 0"
  end

  test "count graphs don't accept an activity" do
    entry = graphs(:pushups).entries.new(logged_on: Date.current, count: 1, activity: activities(:lifting))
    assert_not entry.valid?
    assert_includes entry.errors[:activity], "must be blank"
  end

  test "activity graphs require an activity from the same graph" do
    other_graph = graphs(:pushups).user.graphs.create!(name: "Other", mode: "activity", color: "#000000")
    entry = graphs(:exercise).entries.new(logged_on: Date.current, activity: other_graph.activities.create!(name: "Swim", color: "#ffffff"))

    assert_not entry.valid?
    assert_includes entry.errors[:activity], "must belong to this graph"
  end

  test "can't be logged in the future" do
    entry = graphs(:pushups).entries.new(logged_on: Date.current + 1, count: 1)
    assert_not entry.valid?
    assert_includes entry.errors[:logged_on], "can't be in the future"
  end

  test "allows only one entry per graph per day" do
    entry = graphs(:pushups).entries.new(logged_on: entries(:yesterday_pushups).logged_on, count: 1)
    assert_not entry.valid?
    assert_includes entry.errors[:logged_on], "has already been taken"
  end

  test "color comes from the activity in activity graphs and from the graph in count graphs" do
    assert_equal "#cf222e", entries(:yesterday_lifting).color
    assert_equal "#216e39", entries(:yesterday_pushups).color
  end
end
