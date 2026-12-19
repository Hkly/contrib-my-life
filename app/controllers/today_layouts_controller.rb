class TodayLayoutsController < ApplicationController
  def update
    layout = params.expect(:today_layout)
    cookies.permanent[:today_layout] = layout if TodayHelper::LAYOUTS.include?(layout)
    redirect_to today_path, status: :see_other
  end
end
