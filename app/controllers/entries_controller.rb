class EntriesController < ApplicationController
  include GraphScoped

  before_action :set_entry

  def edit
  end

  def update
    saved = @entry.update(entry_params)

    if today_card_request?
      render_today_card notice: ("Saved." if saved), status: saved ? :ok : :unprocessable_entity
    elsif saved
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

    if today_card_request?
      render_today_card notice: "Cleared."
    else
      respond_to do |format|
        format.turbo_stream do
          flash.now[:notice] = "Cleared."
          render :update
        end
        format.html { redirect_to @graph, notice: "Cleared.", status: :see_other }
      end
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

    # Forms on the Today page live in a per-graph Turbo Frame and get that card back.
    def today_card_request?
      turbo_frame_request_id == helpers.dom_id(@graph, :today)
    end

    def render_today_card(notice:, status: :ok)
      render partial: "today/card", formats: :html, locals: { graph: @graph, entry: @entry, notice: notice }, status: status
    end
end
