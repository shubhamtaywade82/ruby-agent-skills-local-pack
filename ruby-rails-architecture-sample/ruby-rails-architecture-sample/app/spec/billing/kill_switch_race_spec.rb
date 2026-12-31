require "rails_helper"

RSpec.describe Billing::RefundProcessing, "while the switch is turned off" do
  self.use_transactional_tests = false

  after { ApplicationRecord.lease_connection.execute("TRUNCATE accounts CASCADE") }

  it "makes the switch-off wait for a claim in progress, and nothing is claimed after it" do
    account = create_account(automatic_refunds: true)
    first, second = create_refund(account), create_refund(account)
    gateway = instance_double(Billing::Gateway, refund: Billing::Gateway::Receipt.new(refund_id: "re_1"))
    process = ->(refund) { Tenancy.with_account(account.id) { described_class.new(refund.id, gateway:).call } }
    claiming, order = Queue.new, Queue.new

    allow_any_instance_of(Billing::Refund).to receive(:claim!).and_wrap_original do |claim|
      claiming << true
      sleep 0.3 # the switch-off arrives now
      claim.call.tap { order << :claimed }
    end

    worker = Thread.new { Rails.application.executor.wrap { process.call(first) } }
    claiming.pop
    account.update!(automatic_refunds: false)
    order << :switched_off
    worker.join
    process.call(second)

    expect([ order.pop, order.pop ]).to eq(%i[claimed switched_off])
    expect(as(account) { [ first.reload.status, second.reload.status ] }).to eq(%w[succeeded requested])
  end
end
