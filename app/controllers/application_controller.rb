class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def render_turbo_flash
    turbo_stream.replace("flash", partial: "shared/flash")
  end

  def turbo_close_offcanvas_flash
    [
      render_turbo_flash,
      turbo_stream.update(:offcanvas, "")
    ]
  end
end
