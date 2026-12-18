class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  around_action :use_user_time_zone

  helper_method :password_resets_enabled?

  private
    def password_resets_enabled?
      Rails.configuration.x.password_resets_enabled
    end

    def use_user_time_zone(&)
      Time.use_zone(authenticated? ? Current.user.time_zone : "UTC", &)
    end
end
