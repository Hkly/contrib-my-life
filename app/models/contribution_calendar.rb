class ContributionCalendar
  WEEKS = 53
  LEVELS = 4

  Day = Data.define(:date, :entry, :level) do
    def future?
      date > Date.current
    end
  end

  attr_reader :graph, :end_date, :week_count

  def initialize(graph, end_date: Date.current, week_count: WEEKS)
    @graph = graph
    @end_date = end_date
    @week_count = week_count
  end

  def start_date
    end_date.beginning_of_week(:sunday) - (week_count - 1).weeks
  end

  def weeks
    days.each_slice(7).to_a
  end

  # One entry per week column: the month name where a new month starts, otherwise nil.
  def month_labels
    week_starts = Array.new(week_count) { |i| start_date + i.weeks }
    labels = week_starts.each_with_index.map do |date, i|
      I18n.l(date, format: "%b") if i.zero? || date.month != week_starts[i - 1].month
    end

    # A month name needs about two columns, so drop the first label if the next one would overlap it.
    labels[0] = nil if labels.drop(1).take(2).any?
    labels
  end

  def days
    (start_date..end_date.end_of_week(:sunday)).map { |date| day(date, entries_by_date[date]) }
  end

  def day(date, entry)
    Day.new(date, entry, level_for(entry))
  end

  # Like GitHub, count graphs shade each day relative to the busiest day shown.
  def level_for(entry)
    return 0 unless entry
    return LEVELS unless graph.mode_count?

    (entry.count * LEVELS / max_count.to_f).ceil.clamp(1, LEVELS)
  end

  private
    def entries_by_date
      @entries_by_date ||= graph.entries.where(logged_on: start_date..end_date).includes(:activity, :graph).index_by(&:logged_on)
    end

    def max_count
      @max_count ||= entries_by_date.values.filter_map(&:count).max
    end
end
