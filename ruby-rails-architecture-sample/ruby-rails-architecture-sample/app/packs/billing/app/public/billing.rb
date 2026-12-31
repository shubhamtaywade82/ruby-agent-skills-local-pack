# Everything the rest of the application may ask of billing.
module Billing
  class KeyReused < StandardError; end
  class InFlight < StandardError; end
  class AlreadyPaid < StandardError; end

  RefundStatus = Data.define(:key, :status, :amount_cents)

  def self.table_name_prefix = "billing_"

  # Raises for a gateway that must not run in this environment.
  def self.check_configuration!
    Gateway.permitted!(Rails.configuration.x.refund_gateway)
  end

  # Records that money is owed. Call it inside the transaction that creates the debt:
  # both are saved or neither is. Nothing leaves the process until after the commit.
  def self.request_refund(key:, payment_id:, amount_cents:)
    Tenancy.transaction do
      refund = Refund.create_with(payment_id:, amount_cents:)
                     .create_or_find_by!(account_id: Tenancy.account_id, key:)

      unless refund.payment_id == payment_id && refund.amount_cents == amount_cents
        raise KeyReused, "#{key} already names a different refund"
      end

      ProcessRefundJob.perform_later(refund.id) if refund.previously_new_record?
      refund.summary
    end
  end

  # Closes a refund that someone paid another way. The caller must be authorized:
  # billing records who it was, it cannot check that they may.
  def self.mark_paid_by_hand(key, operator:, reason:, evidence:)
    ManualClosure.new(key, operator:, reason:, evidence:).call
  end

  def self.refund_for(key)
    Tenancy.transaction { Refund.find_by(account_id: Tenancy.account_id, key:)&.summary }
  end
end
