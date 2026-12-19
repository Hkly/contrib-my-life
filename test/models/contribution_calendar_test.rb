require "test_helper"

class ContributionCalendarTest < ActiveSupport::TestCase
  test "builds Sunday-first weeks that end with the week of the end date" do
    end_date = Date.new(2026, 12, 16) # a Wednesday
    weeks = ContributionCalendar.new(graphs(:pushups), end_date: end_date).weeks

    assert_equal ContributionCalendar::WEEKS, weeks.size
    assert weeks.all? { |week| week.size == 7 && week.first.date.sunday? }
    assert_equal Date.new(2026, 12, 19), weeks.last.last.date
  end

  test "attaches entries to their days" do
    entry = entries(:yesterday_pushups)
    day = ContributionCalendar.new(graphs(:pushups)).weeks.flatten.find { |d| d.date == entry.logged_on }

    assert_equal entry, day.entry
  end

  test "count levels are relative to the busiest day shown" do
    graph = graphs(:pushups)
    { 2 => 1, 3 => 6, 4 => 15 }.each { |days_ago, count| graph.entries.create!(logged_on: Date.current - days_ago, count: count) }
    levels = ContributionCalendar.new(graph).days.select(&:entry).to_h { |day| [ day.entry.count, day.level ] }

    assert_equal({ 1 => 1, 6 => 2, 15 => 3, 20 => 4 }, levels)
  end

  test "empty days are level 0 and activity days use the top level" do
    days = ContributionCalendar.new(graphs(:exercise)).days

    assert_equal 0, days.find { |day| day.entry.nil? && !day.future? }.level
    assert_equal ContributionCalendar::LEVELS, days.find(&:entry).level
  end

  test "can show fewer weeks" do
    assert_equal 8, ContributionCalendar.new(graphs(:pushups), week_count: 8).weeks.size
  end

  test "month labels mark the first week column of each month" do
    labels = ContributionCalendar.new(graphs(:pushups), end_date: Date.new(2026, 12, 16)).month_labels

    assert_equal ContributionCalendar::WEEKS, labels.size
    assert_equal [ "Dec", nil, nil, "Jan" ], labels.first(4)
    assert_equal %w[Dec Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec], labels.compact
  end

  test "month labels drop the first label when the next one is too close" do
    labels = ContributionCalendar.new(graphs(:pushups), end_date: Date.new(2026, 12, 16), week_count: 3).month_labels

    assert_equal [ nil, "Dec", nil ], labels
  end
end
