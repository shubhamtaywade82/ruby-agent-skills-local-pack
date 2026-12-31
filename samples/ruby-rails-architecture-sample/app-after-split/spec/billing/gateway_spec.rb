require "rails_helper"

RSpec.describe Billing::Gateway, ".permitted!" do
  it "allows the fake gateway in development and test" do
    expect(described_class.permitted!("Billing::FakeGateway", local: true)).to eq("Billing::FakeGateway")
  end

  it "refuses it anywhere else" do
    expect { described_class.permitted!("Billing::FakeGateway", local: false) }
      .to raise_error(Billing::Gateway::Misconfigured)
  end

  it "refuses a name it was not told about, before loading anything" do
    expect { described_class.permitted!("Kernel", local: true) }.to raise_error(Billing::Gateway::Misconfigured)
  end

  it "allows a listed live adapter everywhere" do
    stub_const("Billing::Gateway::LIVE", [ "Billing::AcmeGateway" ])

    expect(described_class.permitted!("Billing::AcmeGateway", local: false)).to eq("Billing::AcmeGateway")
  end
end
