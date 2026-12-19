module TodayHelper
  LAYOUTS = %w[cards compact].freeze
  RECENT_WEEKS = 8
  COMPACT_ACTIVITY_COUNT = 3
  COMPACT_RECENT_DAYS = 5

  # Saved in a cookie, so each browser keeps its own choice (for example compact on a phone, cards on a laptop).
  def today_layout
    LAYOUTS.include?(cookies[:today_layout]) ? cookies[:today_layout] : LAYOUTS.first
  end

  def today_layout_compact?
    today_layout == "compact"
  end

  # Splits a graph's activities into the few shown in a compact row and the rest, for the More list.
  # Today's activity is always shown, so the row says what's logged.
  def compact_activity_choices(graph, entry)
    activities = graph.activities_by_recent_use
    shown = activities.first(COMPACT_ACTIVITY_COUNT)
    shown[-1] = entry.activity if entry.persisted? && shown.exclude?(entry.activity)
    [ shown, activities - shown ]
  end

  # The last few days, ending today. Count levels use the same window as the cards, so the shades match.
  def compact_recent_days(graph)
    ContributionCalendar.new(graph, week_count: RECENT_WEEKS).days.reject(&:future?).last(COMPACT_RECENT_DAYS)
  end
end
