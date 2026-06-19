class ProductionOrderMailerJob < ApplicationJob
  queue_as :default

  def perform(production_order_id)
    production_order = ProductionOrder.find(production_order_id)
    message = ProductionOrderMailer.with(production_order: production_order).production_request
    message.deliver_now

    EmailDelivery.create!(
      recipient: production_order.user || User.first,
      record: production_order,
      status: "sent",
      mailer_class: "ProductionOrderMailer",
      mailer_method: "production_request",
      recipient_email: ProductionOrderBuilder::RECIPIENT_EMAIL,
      subject: message.subject,
      sent_at: Time.current
    )
  rescue StandardError => e
    EmailDelivery.create!(
      recipient: production_order.user || User.first,
      record: production_order,
      status: "failed",
      mailer_class: "ProductionOrderMailer",
      mailer_method: "production_request",
      recipient_email: ProductionOrderBuilder::RECIPIENT_EMAIL,
      subject: "Заявка на производство ##{production_order.id}",
      error_message: e.message
    )
    raise
  end
end
