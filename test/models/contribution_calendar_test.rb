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
end
