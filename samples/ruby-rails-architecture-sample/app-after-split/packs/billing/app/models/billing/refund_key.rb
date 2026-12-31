module Billing
  # Which side owns a key. The unique index settles a race, so the account's flag
  # only matters the first time a key is seen.
  class RefundKey < ApplicationRecord
    BACKENDS = { "local" => "Billing::LocalBackend", "remote" => "Billing::RemoteBackend" }.freeze

    # Call inside the transaction that records the refund. A second caller waits
    # here until the first commits, and then gets the same answer.
    def self.claim(key)
      create_with(backend: default_for(key)).create_or_find_by!(account_id: Tenancy.account_id, key:).side
    end

    def self.owner(key)
      find_by(account_id: Tenancy.account_id, key:)&.side || LocalBackend
    end

    # A key recorded before this table existed is a local one.
    def self.default_for(key)
      return "local" if LocalBackend.refund_for(key)

      Tenancy.settings.billing_service ? "remote" : "local"
    end
    private_class_method :default_for

    def side = BACKENDS.fetch(backend).constantize
  end
end
