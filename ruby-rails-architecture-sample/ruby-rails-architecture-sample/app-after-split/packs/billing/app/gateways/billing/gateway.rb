module Billing
  # The only refund class billing knows. Adapters translate vendor errors into these.
  class Gateway
    class Error < StandardError; end
    class Unavailable < Error; end # outcome unknown: timeout, 5xx, dropped connection
    class Declined < Error; end    # the provider answered and refused

    class Misconfigured < Error; end

    Receipt = Data.define(:refund_id)

    # Adapters that move real money. The sample has none, so outside development
    # and test it refuses to boot until you write one and name it here.
    LIVE = [].freeze
    LOCAL_ONLY = [ "Billing::FakeGateway" ].freeze

    def self.permitted!(name, local: Rails.env.local?)
      return name if (local ? LIVE + LOCAL_ONLY : LIVE).include?(name)

      raise Misconfigured, "refund gateway #{name.inspect} is not allowed in #{Rails.env}"
    end

    def self.current
      permitted!(Rails.configuration.x.refund_gateway).constantize.new
    end

    def refund(reference:, payment_id:, amount_cents:)
      raise NotImplementedError, "#{self.class}#refund"
    end

    # Returns a Receipt, or nil when the provider has no refund with this reference.
    def lookup(reference)
      raise NotImplementedError, "#{self.class}#lookup"
    end
  end
end
