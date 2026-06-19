Rails.application.config.after_initialize do
  MissionControl::Jobs.base_controller_class = "ApplicationController"
end
