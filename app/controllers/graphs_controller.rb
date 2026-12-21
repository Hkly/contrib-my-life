class GraphsController < ApplicationController
  before_action :set_graph, only: %i[ show edit update destroy ]

  def index
    @graphs = Current.user.graphs.order(:created_at).includes(:activities)
  end

  def show
    @calendar = ContributionCalendar.new(@graph)
    @todays_entry = @graph.entries.new(logged_on: Date.current) unless @graph.entries.exists?(logged_on: Date.current)
  end

  def new
    @graph = Current.user.graphs.new
  end

  def create
    @graph = Current.user.graphs.new(params.expect(graph: [ :emoji, :name, :mode, :color, activities_attributes: [ [ :name, :color ] ] ]))

    if @graph.save
      redirect_to @graph, notice: "Graph created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @graph.update(params.expect(graph: [ :emoji, :name, :color ]))
      redirect_to @graph, notice: "Graph updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @graph.destroy
    redirect_to graphs_path, notice: "Graph deleted.", status: :see_other
  end

  private
    def set_graph
      @graph = Current.user.graphs.find(params[:id])
    end
end
