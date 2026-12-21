class ActivitiesController < ApplicationController
  include GraphScoped

  before_action :require_activity_mode
  before_action :set_activity, only: %i[ edit update destroy ]

  def new
    @activity = @graph.activities.new(color: @graph.next_activity_color)
  end

  def create
    @activity = @graph.activities.new(activity_params)

    if @activity.save
      redirect_to @graph, notice: "Activity added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @activity.update(activity_params)
      redirect_to @graph, notice: "Activity updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @activity.destroy
    redirect_to @graph, notice: "Activity deleted.", status: :see_other
  end

  private
    def require_activity_mode
      redirect_to @graph, alert: "Only activity graphs have activities." unless @graph.mode_activity?
    end

    def set_activity
      @activity = @graph.activities.find(params[:id])
    end

    def activity_params
      params.expect(activity: [ :name, :color ])
    end
end
