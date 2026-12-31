require "rails_helper"

RSpec.describe Billing::ManualClosure do
  let(:account) { create_account(automatic_refunds: true) }
  let(:gateway) { instance_double(Billing::Gateway) }
  let(:proof) { { operator: "asha@example.com", reason: "card closed", evidence: "bank transfer 7781" } }

  def close(refund, **overrides)
    Tenancy.with_account(account.id) do
      described_class.new(refund.key, **proof, gateway:, **overrides).call
    end
  end

  def stored(refund) = as(account) { refund.reload }

  # A refund that has been "sending" for longer than any call could take.
  def stuck = create_refund(account, status: "sending", updated_at: 1.hour.ago)

  it "records who closed it, why and on what proof, and it is never sent" do
    refund = create_refund(account)

    2.times { close(refund) }
    Tenancy.with_account(account.id) { Billing::RefundProcessing.new(refund.id, gateway:).call }

    expect(stored(refund)).to have_attributes(status: "paid_by_hand", closed_by: "asha@example.com",
                                              closed_evidence: "bank transfer 7781", closed_at: be_present)
  end

  it "refuses a blank operator, reason or proof" do
    refund = create_refund(account)

    expect { close(refund, evidence: " ") }.to raise_error(ArgumentError, "missing: evidence")
    expect(stored(refund)).to be_requested
  end

  it "is refused by the database too" do
    refund = create_refund(account)

    expect { as(account) { refund.update_columns(status: "paid_by_hand") } }
      .to raise_error(ActiveRecord::CheckViolation)
  end

  it "waits while a call may still be in flight" do
    refund = create_refund(account, status: "sending")

    expect { close(refund) }.to raise_error(Billing::InFlight)
  end

  it "asks the provider first, and records its payment instead" do
    refund = stuck
    allow(gateway).to receive(:lookup).and_return(Billing::Gateway::Receipt.new(refund_id: "re_1"))

    expect { close(refund) }.to raise_error(Billing::AlreadyPaid)
    expect(stored(refund)).to have_attributes(status: "succeeded", provider_refund_id: "re_1")
  end

  it "closes a stuck refund the provider does not have" do
    refund = stuck
    allow(gateway).to receive(:lookup).and_return(nil)

    close(refund)

    expect(stored(refund)).to be_paid_by_hand
  end

  it "stops when a worker claimed it after it was checked" do
    refund = create_refund(account)

    as(account) do
      refund.claim!
      expect { refund.mark_paid_by_hand!(from: "requested", **proof) }
        .to raise_error(Billing::Refund::InvalidTransition, /check again/)
    end
  end

  it "will not close a refund the provider already made" do
    done = create_refund(account, status: "succeeded", provider_refund_id: "re_9")

    expect { close(done) }.to raise_error(Billing::Refund::InvalidTransition)
  end
end
