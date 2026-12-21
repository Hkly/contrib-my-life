module GraphsHelper
  EMPTY_SQUARE_COLORS = { light: "#ebedf0", dark: "#2d333b" }.freeze
  ACTIVITY_PLACEHOLDERS = %w[ Lifting Cardio Stretching ].freeze
  # Share of the graph color mixed into the empty color for count levels 1 through 4.
  LEVEL_WEIGHTS = [ 0, 0.4, 0.6, 0.8, 1.0 ].freeze

  # Activity pill colors, driven by aria-pressed so the page can flip them before the save finishes.
  def pill_state_classes
    "border-gray-300 bg-white hover:bg-gray-50 active:bg-gray-100 dark:border-gray-700 dark:bg-gray-800 dark:hover:bg-gray-700 dark:active:bg-gray-600 " \
      "aria-pressed:border-gray-900 aria-pressed:bg-gray-900 aria-pressed:text-white " \
      "dark:aria-pressed:border-gray-100 dark:aria-pressed:bg-gray-100 dark:aria-pressed:text-gray-900"
  end

  # Tapping the selected activity again clears the day. Its _method comes after the form's hidden one, so it wins.
  def activity_button_options(graph, entry, activity)
    if entry.persisted? && entry.activity_id == activity.id
      { name: "_method", value: "delete", title: "#{activity.name} (click again to clear)", aria: { pressed: true },
        data: { square_color: level_color(graph, 0), clears_day: true } }
    else
      { name: "entry[activity_id]", value: activity.id, title: activity.name, aria: { pressed: false },
        data: { square_color: activity.color } }
    end
  end

  def calendar_grid_id(graph)
    "graph_#{graph.id}_calendar"
  end

  def square_id(graph, date)
    "graph_#{graph.id}_#{date.iso8601}"
  end

  def square_color(graph, day)
    return level_color(graph, 0) unless day.entry

    graph.mode_count? ? level_color(graph, day.level) : day.entry.color
  end

  # Count levels blend into the theme's empty color, so light-dark() picks the right shade for the active theme.
  def level_color(graph, level)
    light, dark = EMPTY_SQUARE_COLORS.values_at(:light, :dark).map { |base| mix_colors(graph.color, base, LEVEL_WEIGHTS.fetch(level)) }
    "light-dark(#{light}, #{dark})"
  end

  def square_title(day)
    "#{l(day.date, format: :long)}: #{day.entry ? day.entry.label : "No entry"}"
  end

  private
    def mix_colors(color, base, weight)
      color_rgb, base_rgb = [ color, base ].map { |hex| hex.delete_prefix("#").scan(/../).map(&:hex) }
      format("#%02x%02x%02x", *color_rgb.zip(base_rgb).map { |c, b| (c * weight + b * (1 - weight)).round })
    end
end
