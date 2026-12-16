class ContributionCalendar
  WEEKS = 53

  Day = Data.define(:date, :entry) do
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
    (start_date..end_date.end_of_week(:sunday)).map { |date| Day.new(date, entries_by_date[date]) }.each_slice(7).to_a
  end

  private
    def entries_by_date
      @entries_by_date ||= graph.entries.where(logged_on: start_date..end_date).includes(:activity, :graph).index_by(&:logged_on)
    end
end
