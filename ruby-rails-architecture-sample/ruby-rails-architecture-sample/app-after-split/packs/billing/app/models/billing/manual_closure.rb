module Billing
  # Closes a refund that was paid another way. It records who, why and on what
  # proof, and takes nobody's word for one that may already be with the provider.
  class ManualClosure
    # Longer than any gateway call can take, its timeouts included.
    IN_FLIGHT = 5.minutes

    def initialize(key, operator:, reason:, evidence:, gateway: Gateway.current)
      @key = key
      @record = { operator:, reason:, evidence: }
      @gateway = gateway

      missing = @record.select { |_name, value| value.blank? }.keys
      raise ArgumentError, "missing: #{missing.join(', ')}" if missing.any?
    end

    def call
      refund = Tenancy.transaction { Refund.find_by!(account_id: Tenancy.account_id, key: @key) }
      seen = refund.status
      confirm_not_paid(refund) if refund.sending?

      Tenancy.transaction { refund.mark_paid_by_hand!(from: seen, **@record) }
    end

    private

    def confirm_not_paid(refund)
      raise InFlight, "#{@key} may still be on its way: try again later" if refund.updated_at > IN_FLIGHT.ago

      receipt = @gateway.lookup(refund.provider_reference) # no transaction is open
      return unless receipt

      Tenancy.transaction { refund.finish!("succeeded", provider_refund_id: receipt.refund_id) }
      raise AlreadyPaid, "the provider already paid #{@key}"
    end
  end
end
