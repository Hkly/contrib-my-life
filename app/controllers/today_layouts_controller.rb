class TodayLayoutsController < ApplicationController
  def update
    Current.user.update(today_layout: params.expect(:today_layout))
    redirect_to today_path, status: :see_other
  end
end
