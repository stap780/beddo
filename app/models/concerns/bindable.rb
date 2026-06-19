module Bindable
  extend ActiveSupport::Concern

  included do
    has_many :bindings, class_name: "Varbind", as: :record, dependent: :destroy
  end
end
