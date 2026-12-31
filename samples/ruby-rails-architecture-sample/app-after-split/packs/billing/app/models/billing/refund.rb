module Billing
  class Refund < ApplicationRecord
    class InvalidTransition < StandardError; end

    # "sending" means the provider may or may not have it. Only a lookup can tell.
    TRANSITIONS = {
      "requested"    => %w[sending paid_by_hand],
      "sending"      => %w[succeeded failed paid_by_hand],
      "succeeded"    => [],
      "failed"       => %w[paid_by_hand],
      "paid_by_hand" => []
    }.freeze

    enum :status, TRANSITIONS.keys.index_by(&:itself), validate: true

    scope :unfinished, -> { where(status: %w[requested sending]) }

    # True for exactly one caller, however many workers race for it.
    def claim!
      with_lock do
        next false unless requested?

        transition_to!("sending")
      end
    end

    # Ignores a second answer for a refund that is already finished.
    def finish!(status, **attributes)
      with_lock do
        next false unless sending?

        transition_to!(status, **attributes)
      end
    end

    # `from` is the state the caller checked. A worker may have moved it since.
    def mark_paid_by_hand!(from:, operator:, reason:, evidence:)
      with_lock do
        next false if paid_by_hand?
        raise InvalidTransition, "refund #{id} is now #{status}, not #{from}: check again" unless status == from

        transition_to!("paid_by_hand", closed_by: operator, closed_reason: reason,
                                       closed_evidence: evidence, closed_at: Time.current)
      end
    end

    def transition_to!(new_status, **attributes)
      unless TRANSITIONS.fetch(status).include?(new_status)
        raise InvalidTransition, "refund #{id}: #{status} -> #{new_status}"
      end

      update!(status: new_status, **attributes)
    end

    # What this account's refund is called at the provider, which serves every account.
    def provider_reference = "#{account_id}:#{key}"

    def summary = RefundStatus.new(key:, status:, amount_cents:)
  end
end
