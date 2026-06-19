class ProductionOrderBuilder
  RECIPIENT_EMAIL = "panaet80@gmail.com"

  def self.call(user: nil, manual: false)
    new(user: user, manual: manual).call
  end

  def initialize(user: nil, manual: false)
    @user = user
    @manual = manual
  end

  def call
    orders = Order.available_for_production.includes(order_items: { variant: :product })
    return if orders.empty?

    production_order = ProductionOrder.create!(user: @user, status: "processing", scheduled_for: Time.current)

    aggregate = Hash.new(0)
    orders.each do |order|
      order.order_items.each do |item|
        product = item.variant&.product
        next unless product

        aggregate[[product.id, product.title]] += item.quantity
      end
    end

    aggregate.each do |(product_id, title), quantity|
      production_order.production_order_items.create!(
        product_id: product_id,
        production_title: title,
        title: title,
        quantity: quantity
      )
    end

    attach_files!(production_order, orders)
    orders.update_all(production_order_id: production_order.id, status: "sent_to_production", updated_at: Time.current)

    production_order.update!(status: "completed", completed_at: Time.current)
    ProductionOrderMailerJob.perform_later(production_order.id)
    production_order
  end

  private

  def attach_files!(production_order, orders)
    summary_io = ProductionOrderExcel.summary(production_order)
    detail_io = ProductionOrderExcel.detail(orders)

    production_order.summary_file.attach(
      io: summary_io,
      filename: "production_summary_#{production_order.id}.xlsx",
      content_type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    )
    production_order.detail_file.attach(
      io: detail_io,
      filename: "production_detail_#{production_order.id}.xlsx",
      content_type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    )
  end
end
