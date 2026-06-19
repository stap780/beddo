module WbApi
  class OrdersSyncJob < ApplicationJob
    queue_as :default

    def perform(wb_id, since_iso8601 = nil, to_iso8601 = nil)
      wb = Wb.find(wb_id)
      since = since_iso8601.present? ? Time.zone.parse(since_iso8601) : 7.days.ago
      to = to_iso8601.present? ? Time.zone.parse(to_iso8601) : Time.current
      OrdersSync.call(wb: wb, since: since, to: to)
    end
  end
end
