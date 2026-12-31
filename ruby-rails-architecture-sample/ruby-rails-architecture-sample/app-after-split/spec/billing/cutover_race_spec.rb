require "rails_helper"

# Real threads and real commits: the point is what the database does while two
# requests are both unfinished.
RSpec.describe Billing, "when an account is switched while a request is in flight" do
  self.use_transactional_tests = false

  after { ApplicationRecord.lease_connection.execute("TRUNCATE accounts CASCADE") }

  # Until the second request is waiting for the first, or has already got past it.
  def wait_for(thread)
    sql = "SELECT count(*) FROM pg_stat_activity WHERE wait_event_type = 'Lock' AND datname = current_database()"
    blocked = -> { ApplicationRecord.uncached { ApplicationRecord.lease_connection.select_value(sql) }.positive? }

    Timeout.timeout(5) { sleep 0.02 until !thread.alive? || blocked.call }
  end

  it "creates the refund on one side only" do
    account = create_account
    inserted, release = Queue.new, Queue.new
    request = -> { Billing.request_refund(key: "k1", payment_id: "pay_1", amount_cents: 500) }
    in_thread = lambda do |&work|
      Thread.new { Rails.application.executor.wrap { Tenancy.with_account(account.id, &work) } }
    end

    first = in_thread.call do
      Tenancy.transaction do
        request.call # chooses the local side, not committed yet
        inserted << true
        release.pop
      end
    end
    inserted.pop
    account.update!(billing_service: true)
    second = in_thread.call { request.call } # would choose the remote side
    wait_for(second)
    release << true
    [ first, second ].each(&:join)

    expect(as(account) { [ Billing::Refund.count, Billing::RemoteRefund.count ] }).to eq([ 1, 0 ])
  end
end
