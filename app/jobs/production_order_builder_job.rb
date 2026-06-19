class ProductionOrderBuilderJob < ApplicationJob
  queue_as :default

  def perform(user_id = nil, manual: false)
    user = User.find_by(id: user_id)
    ProductionOrderBuilder.call(user: user, manual: manual)
  end
end
