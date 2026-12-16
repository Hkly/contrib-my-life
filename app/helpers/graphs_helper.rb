module GraphsHelper
  EMPTY_SQUARE_COLOR = "#ebedf0"

  def square_id(graph, date)
    "graph_#{graph.id}_#{date.iso8601}"
  end

  def square_color(entry)
    entry&.persisted? ? entry.color : EMPTY_SQUARE_COLOR
  end

  def square_title(date, entry)
    label = entry&.persisted? ? entry.label : "No entry"
    "#{l(date, format: :long)}: #{label}"
  end
end
