class EntriesController < ApplicationController
  include GraphScoped

  before_action :set_entry

  def edit
  end

  def update
    if @entry.update(entry_params)
      respond_to do |format|
        format.turbo_stream { flash.now[:notice] = "Saved." }
        format.html { redirect_to @graph, notice: "Saved." }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @entry.destroy if @entry.persisted?
    @entry = @graph.entries.new(logged_on: @entry.logged_on)

    respond_to do |format|
      format.turbo_stream do
        flash.now[:notice] = "Cleared."
        render :update
      end
      format.html { redirect_to @graph, notice: "Cleared.", status: :see_other }
    end
  end

  private
    def set_entry
      @entry = @graph.entries.find_or_initialize_by(logged_on: Date.iso8601(params[:date]))
    rescue Date::Error
      head :not_found
    end

    def entry_params
      params.expect(entry: [ :count, :activity_id ])
    end
end
