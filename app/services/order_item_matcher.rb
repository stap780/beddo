class OrderItemMatcher
  def self.call(account:, external_key:)
    new(account: account, external_key: external_key).call
  end

  def initialize(account:, external_key:)
    @account = account
    @external_key = external_key.to_s.strip
  end

  def call
    return if @account.blank? || @external_key.blank?

    binding = Varbind.find_by(bindable: @account, value: @external_key)
    binding&.record
  end
end
