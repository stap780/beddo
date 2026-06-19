module WbApi
  class OrdersSync
    LIMIT = 1000

    def self.call(wb:, since: 7.days.ago, to: Time.current)
      new(wb: wb, since: since, to: to).call
    end

    def initialize(wb:, since:, to:)
      @wb = wb
      @since = since
      @to = to
      @client = Client.new(@wb)
      @imported = 0
    end

    attr_reader :imported

    def call
      next_cursor = 0
      date_from = @since.to_i
      date_to = @to.to_i

      loop do
        response = @client.get(
          "/api/v3/orders",
          params: {
            limit: LIMIT,
            next: next_cursor,
            dateFrom: date_from,
            dateTo: date_to
          }
        )

        orders = Array(response["orders"])
        orders.each { |record| import_order!(record) }

        next_cursor = response["next"].to_i
        break if orders.empty? || next_cursor.zero?
      end

      @imported
    end

    private

    def import_order!(record)
      external_id = record["id"].to_s
      return if external_id.blank?

      order = Order.find_or_initialize_by(source: "wb", external_id: external_id)
      return if order.persisted? && order.production_order_id.present?

      order.assign_attributes(
        wb: @wb,
        ozon: nil,
        mvideo: nil,
        number: record["orderUid"],
        synced_at: Time.current
      )
      order.status = "new" if order.new_record?
      order.save!

      order.order_items.destroy_all

      nm_id = record["nmId"].to_s
      variant = OrderItemMatcher.call(account: @wb, external_key: nm_id)

      order.order_items.create!(
        variant: variant,
        external_sku: nm_id,
        sku: record["article"].to_s,
        title: record["article"].to_s,
        quantity: 1,
        price: price_from(record)
      )

      @imported += 1
    end

    def price_from(record)
      raw = record["convertedPrice"] || record["price"]
      return if raw.blank?

      BigDecimal(raw.to_s) / 100
    rescue ArgumentError
      nil
    end
  end
end
