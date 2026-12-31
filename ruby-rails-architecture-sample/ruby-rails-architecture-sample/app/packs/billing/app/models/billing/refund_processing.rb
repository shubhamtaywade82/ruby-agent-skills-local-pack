module Billing
  # Sends a refund at most once. After an unknown outcome it asks the provider;
  # it never sends blindly. No transaction is open while it talks to the provider.
  class RefundProcessing
    class Unconfirmed < StandardError; end

    def initialize(refund_id, gateway: Gateway.current)
      @refund_id = refund_id
      @gateway = gateway
    end

    def call
      refund, claimed = claim

      if claimed
        send_to_provider(refund)
      elsif refund.sending?
        confirm_with_provider(refund) # a lookup moves no money, so the switch does not stop it
      end
    end

    private

    # The switch is read and the refund claimed in one step. FOR SHARE makes a
    # switch-off wait for this transaction, and makes this one see a switch-off
    # that committed first.
    def claim
      Tenancy.transaction do
        refund = Refund.find(@refund_id)
        [ refund, Tenancy.settings(lock: true).automatic_refunds && refund.claim! ]
      end
    end

    def send_to_provider(refund)
      receipt = @gateway.refund(reference: refund.provider_reference, payment_id: refund.payment_id,
                                amount_cents: refund.amount_cents)
      finish(refund, "succeeded", provider_refund_id: receipt.refund_id)
    rescue Gateway::Declined
      finish(refund, "failed")
    end

    def confirm_with_provider(refund)
      receipt = @gateway.lookup(refund.provider_reference)
      raise Unconfirmed, "refund #{refund.id}: the provider has no record of it" unless receipt

      finish(refund, "succeeded", provider_refund_id: receipt.refund_id)
    end

    def finish(refund, status, **attributes)
      if Tenancy.transaction { refund.finish!(status, **attributes) }
        announce("refund_finished.billing", refund, status)
      elsif status == "succeeded" && refund.paid_by_hand?
        # A person closed it, and the provider paid it as well. Somebody must look.
        announce("refund_paid_twice.billing", refund, status)
      end
    end

    def announce(event, refund, status)
      ActiveSupport::Notifications.instrument(event, account_id: refund.account_id, key: refund.key, status:)
    end
  end
end
