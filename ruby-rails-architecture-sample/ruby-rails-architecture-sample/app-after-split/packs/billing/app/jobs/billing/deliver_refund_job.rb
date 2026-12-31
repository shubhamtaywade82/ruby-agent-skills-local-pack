module Billing
  class DeliverRefundJob < ApplicationJob
    include Tenancy::Job

    retry_on ServiceClient::Unavailable, wait: :polynomially_longer, attempts: 8

    def perform(request_id)
      request = claim(request_id)

      deliver(request) if request
    end

    private

    # The same guarantee as the local side: no delivery starts after a switch-off
    # has committed. Sending one twice is made safe by the idempotency key.
    def claim(request_id)
      Tenancy.transaction do
        next unless Tenancy.settings(lock: true).automatic_refunds

        request = RemoteRefund.find(request_id)
        request unless request.delivered_at
      end
    end

    # No transaction is open during the call.
    def deliver(request)
      status = ServiceClient.new.request_refund(idempotency_key: "#{request.account_id}:#{request.key}",
                                                payment_id: request.payment_id,
                                                amount_cents: request.amount_cents)
      record(request, status)
    rescue ServiceClient::Refused => e
      Rails.logger.error("event=refund_refused request_id=#{request.id} reason=#{e.message}")
      record(request, "failed")
    end

    # The webhook can arrive before this answer. Never replace a final status.
    def record(request, status)
      Tenancy.transaction do
        request.with_lock do
          request.status = status if request.status == "requested"
          request.update!(delivered_at: Time.current)
        end
      end
    end
  end
end
