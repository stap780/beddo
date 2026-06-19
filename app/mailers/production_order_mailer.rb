class ProductionOrderMailer < ApplicationMailer
  default to: ProductionOrderBuilder::RECIPIENT_EMAIL

  def production_request
    @production_order = params[:production_order]
    if @production_order.summary_file.attached?
      attachments[@production_order.summary_file.filename.to_s] = @production_order.summary_file.download
    end
    if @production_order.detail_file.attached?
      attachments[@production_order.detail_file.filename.to_s] = @production_order.detail_file.download
    end

    mail(subject: "Заявка на производство ##{@production_order.id}")
  end
end
