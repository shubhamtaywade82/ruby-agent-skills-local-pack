# The same methods as before. Callers cannot tell which side does the work.
module Billing
  class KeyReused < StandardError; end
  class InFlight < StandardError; end
  class AlreadyPaid < StandardError; end
  class ClosedElsewhere < StandardError; end

  RefundStatus = Data.define(:key, :status, :amount_cents)

  def self.table_name_prefix = "billing_"

  # Raises for a gateway that must not run in this environment.
  def self.check_configuration!
    Gateway.permitted!(Rails.configuration.x.refund_gateway)
  end

  # A key stays where it was first recorded, so switching an account over (or
  # back) while requests arrive cannot create the same refund on both sides.
  def self.request_refund(key:, payment_id:, amount_cents:)
    Tenancy.transaction do
      RefundKey.claim(key).request_refund(key:, payment_id:, amount_cents:)
    end
  end

  def self.refund_for(key)
    Tenancy.transaction { RefundKey.owner(key).refund_for(key) }
  end

  # The caller must be authorized: billing records who it was, it cannot check that they may.
  def self.mark_paid_by_hand(key, operator:, reason:, evidence:)
    Tenancy.transaction { RefundKey.owner(key) }
           .mark_paid_by_hand(key, operator:, reason:, evidence:)
  end

  # The service reports the final result here, through a signed webhook.
  def self.record_result(key:, status:)
    RemoteBackend.record_result(key:, status:)
  end
end
