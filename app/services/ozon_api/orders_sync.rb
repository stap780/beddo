module OzonApi
  class OrdersSync
    STATUSES = %w[awaiting_packaging awaiting_deliver delivering delivered].freeze
    LIMIT = 100

    def self.call(ozon:, since: 7.days.ago, to: Time.current)
      new(ozon: ozon, since: since, to: to).call
    end

    def initialize(ozon:, since:, to:)
      @ozon = ozon
      @since = since
      @to = to
      @client = Client.new(@ozon)
      @imported = 0
    end

    attr_reader :imported

    def call
      cursor = ""
      loop do
        response = @client.post(
          "/v4/posting/fbs/list",
          {
            sort_dir: "ASC",
            filter: {
              since: @since.utc.iso8601(3),
              to: @to.utc.iso8601(3),
              statuses: STATUSES
            },
            limit: LIMIT,
            cursor: cursor,
            with: {
              analytics_data: false,
              barcodes: false,
              financial_data: false
            }
          }
        )

        Array(response["postings"]).each { |posting| import_posting!(posting) }

        break unless response["has_next"]

        cursor = response["cursor"].to_s
        break if cursor.blank?
      end

      @imported
    end

    private

    def import_posting!(posting)
      order = Order.find_or_initialize_by(source: "ozon", external_id: posting["posting_number"])
      return if order.persisted? && order.production_order_id.present?

      order.assign_attributes(
        ozon: @ozon,
        wb: nil,
        mvideo: nil,
        number: posting["order_number"],
        synced_at: Time.current
      )
      order.status = "new" if order.new_record?
      order.save!

      order.order_items.destroy_all

      Array(posting["products"]).each do |product|
        offer_id = product["offer_id"].to_s
        variant = OrderItemMatcher.call(account: @ozon, external_key: offer_id)
        price = product.dig("price", "amount") || product["price"]

        order.order_items.create!(
          variant: variant,
          external_sku: offer_id,
          sku: offer_id,
          title: product["name"],
          quantity: product["quantity"].to_i,
          price: price
        )
      end

      @imported += 1
    end
  end
end
