require "rails_helper"

RSpec.describe Webhooks::ProcessEventJob do
  let(:event) do
    Webhooks::Event.create!(provider: "payments", external_id: "evt_1", payload: { id: "evt_1" })
  end

  def run = described_class.perform_now(event.id)

  it "keeps a failed event, notes only the error class and waits before the retry" do
    allow(PaymentWebhookHandler).to receive(:call).and_raise(ArgumentError, "secret@example.com")

    run
    run # not due yet

    expect(PaymentWebhookHandler).to have_received(:call).once
    expect(event.reload).to have_attributes(attempts: 1, last_error: "ArgumentError", claimed_at: nil,
                                            processed_at: nil, failed_at: nil, retry_at: be_future)
  end

  it "gives up after the last attempt and counts it for the alert" do
    allow(PaymentWebhookHandler).to receive(:call).and_raise("boom")

    Webhooks::Event::MAX_ATTEMPTS.times do
      run
      travel 1.day
    end
    run

    expect(PaymentWebhookHandler).to have_received(:call).exactly(Webhooks::Event::MAX_ATTEMPTS).times
    expect(Webhooks::Event.health).to include(pending: 0, failed: 1)
  end

  it "takes over from a worker that died, but only after its lease" do
    allow(PaymentWebhookHandler).to receive(:call)
    Webhooks::Event.claim(event.id) # a worker claims it and is killed

    run
    expect(PaymentWebhookHandler).not_to have_received(:call)

    travel Webhooks::Event::LEASE + 1.second
    run
    expect(event.reload.processed_at).to be_present
  end

  it "has the sweeper send an event whose job was lost" do
    lost = event
    travel 2.minutes

    expect { Webhooks::SweepEventsJob.perform_now }.to have_enqueued_job(described_class).with(lost.id)
  end

  it "has the sweeper leave finished events alone and fail one that died on its last try" do
    event.update!(attempts: Webhooks::Event::MAX_ATTEMPTS, claimed_at: 1.hour.ago, claim_token: "dead")
    Webhooks::Event.create!(provider: "payments", external_id: "evt_2", payload: {}, processed_at: Time.current)
    travel 2.minutes

    expect { Webhooks::SweepEventsJob.perform_now }.not_to have_enqueued_job
    expect(event.reload.failed_at).to be_present
  end
end

RSpec.describe Webhooks::ProcessEventJob, "in two workers at once" do
  self.use_transactional_tests = false

  after { ApplicationRecord.lease_connection.execute("TRUNCATE webhooks_events") }

  it "calls the handler once" do
    event = Webhooks::Event.create!(provider: "payments", external_id: "evt_1", payload: { id: "evt_1" })
    entered, release = Queue.new, Queue.new
    calls = Concurrent::AtomicFixnum.new
    allow(PaymentWebhookHandler).to receive(:call) do
      calls.increment
      entered << true
      release.pop
    end

    worker = -> { Thread.new { Rails.application.executor.wrap { described_class.perform_now(event.id) } } }
    first = worker.call
    entered.pop
    second = worker.call
    second.join(2) # finds it claimed and returns at once
    2.times { release << true } # so a broken claim fails the spec instead of hanging it
    [ first, second ].each(&:join)

    expect(calls.value).to eq(1)
  end
end
