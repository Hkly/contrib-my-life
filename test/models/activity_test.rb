require "test_helper"

class ActivityTest < ActiveSupport::TestCase
  test "strips spaces around the name, so a padded copy counts as a duplicate" do
    activity = graphs(:exercise).activities.new(name: " Lifting  ", color: "#1a7f37")

    assert_equal "Lifting", activity.name
    assert_not activity.valid?
    assert_includes activity.errors[:name], "has already been taken"
  end

  test "names that only differ by case count as duplicates, but keep the casing as typed" do
    activity = graphs(:exercise).activities.new(name: "LIFTING", color: "#1a7f37")

    assert_not activity.valid?
    assert_includes activity.errors[:name], "has already been taken"

    activity.name = "HIIT"
    assert activity.valid?
    assert_equal "HIIT", activity.name
  end
end
