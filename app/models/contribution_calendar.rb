class ContributionCalendar
  WEEKS = 53
  LEVELS = 4

  Day = Data.define(:date, :entry, :level) do
    def future?
      date > Date.current
    end
  end

  attr_reader :graph, :end_date

  def initialize(graph, end_date: Date.current)
    @graph = graph
    @end_date = end_date
  end

  def start_date
    end_date.beginning_of_week(:sunday) - (WEEKS - 1).weeks
  end

  def weeks
    days.each_slice(7).to_a
  end

  def days
    (start_date..end_date.end_of_week(:sunday)).map do |date|
      entry = entries_by_date[date]
      Day.new(date, entry, level_for(entry))
    end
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
