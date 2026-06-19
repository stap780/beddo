module OzonApi
  class OrdersSyncJob < ApplicationJob
    queue_as :default

    def perform(ozon_id, since_iso8601 = nil, to_iso8601 = nil)
      ozon = Ozon.find(ozon_id)
      since = since_iso8601.present? ? Time.zone.parse(since_iso8601) : 7.days.ago
      to = to_iso8601.present? ? Time.zone.parse(to_iso8601) : Time.current
      OrdersSync.call(ozon: ozon, since: since, to: to)
    end
  end
end
