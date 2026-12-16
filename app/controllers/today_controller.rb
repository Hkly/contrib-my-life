class TodayController < ApplicationController
  def show
    @graphs = Current.user.graphs.order(:created_at).includes(:activities)
    @entries_by_graph_id = Entry.where(graph: @graphs, logged_on: Date.current).index_by(&:graph_id)
  end
end
